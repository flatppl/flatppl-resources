"""Reproduce the plot data and report the numbers for the four postcards."""

import ast
import re
from pathlib import Path

import numpy as np
from numpy.polynomial.hermite import hermgauss
from scipy.linalg import solve_triangular, toeplitz
from scipy.optimize import brentq
from scipy.special import logsumexp, ndtr

HERE = Path(__file__).parent


def model(name):
    source = (HERE.parent / "models" / (name + ".flatppl")).read_text()

    def array(key):
        value = re.search(
            rf"^{key} = (\[.*?\])(?: *%[^\n]*)?$", source, re.MULTILINE | re.DOTALL
        )[1]
        return np.array(ast.literal_eval(value), dtype=float)

    return array


def save(name, header, *columns):
    np.savetxt(
        HERE / (name + ".csv"),
        np.column_stack(columns),
        header=header,
        comments="",
        delimiter=",",
        fmt="%.8g",
    )


def hubble():
    array = model("hubble")
    r = array("distance_mpc")
    y = array("velocity_100kms")
    u = array("direction_rows")
    X = np.column_stack((r, u))
    assert X.shape == (24, 4)
    v = np.array([10.0, 5.0, 5.0, 5.0]) ** 2

    def integrate(n):
        # The conditional posterior of all four coefficients is Gaussian.
        # Integrate the remaining scatter with its exponential prior on a log grid.
        z = np.linspace(-9, 8, n)
        sig = np.exp(z)
        tau = 1 / sig**2
        P = (X.T @ X)[None, :, :] * tau[:, None, None] + np.diag(1 / v)[None, :, :]
        V = np.linalg.inv(P)
        m = (V @ (X.T @ y)) * tau[:, None]
        F = tau * ((y - m @ X.T) ** 2).sum(axis=1) + (m**2 / v).sum(axis=1)
        lm = -0.5 * F - 0.5 * np.linalg.slogdet(P)[1] - (len(y) - 1) * z - 0.25 * sig
        w = np.exp(lm - logsumexp(lm))
        mean = w @ m
        # Include the variation in the conditional slope as the scatter varies.
        sd = np.sqrt(w @ (V[:, 0, 0] + (m[:, 0] - mean[0]) ** 2))
        return mean, sd

    m, sd = integrate(4097)

    save("hubble", "distance_mpc,velocity_kms", r, 100 * (y - u @ m[1:]))
    print("Hubble, mean and SD", 100 * m[0], 100 * sd)


def cobe():
    values = model("cobe")
    nu = values("wavenumber_cm")
    y = values("dipole_kjy")
    sd = values("spectrum_sd_kjy")
    V = toeplitz(values("channel_correlation")) * np.outer(sd, sd)
    chol = np.linalg.cholesky(V)

    def shape(wave, t):
        b = 1.438776877 * wave / t
        return 0.001 * 39728.91714298 * wave**3 * (b / t) * np.exp(b) / np.expm1(b) ** 2

    def white(m):
        return solve_triangular(chol, m.T, lower=True).T

    Y = white(y)

    def integrate(step, order):
        # Uniform temperature prior. For fixed T the likelihood is Gaussian in A.
        T = np.linspace(2.0, 4.0, step + 1)
        g = white(shape(nu, T[:, None]))
        sig = 1 / np.sqrt((g * g).sum(axis=1))
        a = (g @ Y) * sig**2
        chi = ((Y - g * a[:, None]) ** 2).sum(axis=1)
        xi, wi = hermgauss(order)
        amp = a[:, None] + sig[:, None] * np.sqrt(2) * xi
        assert amp.min() > 0
        # Integrate the likelihood against the LogNormal(log(3), 1) prior.
        weights = wi * np.exp(-0.5 * np.log(amp / 3) ** 2) / amp
        logw = -0.5 * chi + np.log(sig * weights.sum(axis=1))
        p = np.exp(logw - logsumexp(logw))
        cond = (weights * amp).sum(axis=1) / weights.sum(axis=1)
        mean = p @ T
        stat = np.sqrt(p @ (T - mean) ** 2)
        total = np.hypot(stat, 0.006)
        keep = p > 1.0e-18
        return mean, total, T[keep], p[keep], cond[keep]

    mean, total, T, p, A = integrate(20000, 32)
    wave = np.linspace(0.01, 22, 121)
    curve = (p * A) @ shape(wave, T[:, None])
    temp = np.linspace(mean - 3.6 * total, mean + 3.6 * total, 91)
    # Convolve the thermal fit with the 6 mK Galactic mask uncertainty.
    density = (
        p
        @ np.exp(-0.5 * ((temp - T[:, None]) / 0.006) ** 2)
        / (0.006 * np.sqrt(2 * np.pi))
    )
    save("cobe", "wavenumber_cm,intensity_kjy_sr,sd", nu, y, sd)
    save("spectrum", "wavenumber_cm,mean_kjy_sr", wave, curve)
    save("temperature", "temperature_k,density", temp, density)
    print("COBE, mean and combined SD", mean, total)


def arecibo():
    a = model("arecibo")
    dates = a("periastron_jed_offset")
    dy = a("periastron_sd_microdays") * 0.0864
    elapsed = (dates - 5888.61724869) * 86400
    P = 27906.980895
    gr = -2.40216
    n = np.round(elapsed / P)
    u = n / 1e4
    curv = 0.5 * P * 1e-4 * u**2
    raw = elapsed - P * n
    X = np.column_stack([np.ones(len(n)), u, curv])
    Xw = np.vstack((X / dy[:, None], np.diag([1, 1, 0.5])))
    yw = np.r_[(raw - gr * curv) / dy, 0, 0, 0]
    Q, R = np.linalg.qr(Xw)
    b = np.linalg.solve(R, Q.T @ yw)
    cov = np.linalg.inv(R.T @ R)
    b[2] += gr
    # Shift relative to an orbit keeping the fitted period at the first epoch.
    slope = b[1] + P * 1e-4 * b[2] * u[0]
    baseline = X[0] @ b + slope * (u - u[0])
    y = raw - baseline
    x = 1974.78 + (dates - dates[0]) / 365.25

    shift = 0.5 * P * 1e-4 * b[2] * (u[-1] - u[0]) ** 2
    save("arecibo", "year,shift_s,sd", x, y, dy)
    print(
        "Arecibo, derivative and twice its SD, final shift",
        b[2],
        2 * np.sqrt(cov[2, 2]),
        shift,
    )


def deflection(site, axis):
    # Integrate the linear coefficients at fixed scatter, then integrate over log scatter.
    grid = np.linspace(-12, 4, 1601)
    p = model("principe")
    if site == "sobral":
        Z = np.column_stack([np.ones(7), p("sobral_star_x"), p("sobral_star_y")])
        W = np.kron(np.eye(2), Z)
        f = (
            np.r_[p("sobral_deflection_x"), p("sobral_deflection_y")]
            * 15.8
            / (50 * 6.25)
        )
        y = np.r_[p("sobral_x_data"), p("sobral_y_data")]
        prior = -0.5 * ((grid - np.log(0.01)) / 0.9) ** 2
    else:
        W = np.repeat(np.eye(2), 5, axis=0)
        f = np.r_[p("principe_x_factors"), p("principe_w_factors")] * 0.003 * 184 / 1.75
        y = np.r_[p("principe_x_data"), p("principe_w_data")] + 1.71 * f
        prior = grid - 3 * np.exp(grid)
    A = np.column_stack((3 * f, 0.5 * W))
    U, s, V = np.linalg.svd(A, full_matrices=False)
    r = U.T @ y
    err = np.linalg.norm(y - U @ r) ** 2
    v = np.exp(2 * grid)
    B = v[:, None] + s**2
    logw = prior - 0.5 * (
        (len(y) - len(s)) * 2 * grid
        + np.log(B).sum(axis=1)
        + (r * r / B).sum(axis=1)
        + err / v
    )
    wt = np.exp(logw - logsumexp(logw))
    means = 3 * ((s * r / B) @ V[:, 0])
    sigmas = 3 * np.sqrt((v[:, None] / B) @ (V[:, 0] ** 2))

    def cdf(x):
        return wt @ ndtr((x - means) / sigmas)

    median = brentq(lambda z: cdf(z) - 0.5, -5, 6)
    pe = brentq(lambda w: cdf(median + w) - cdf(median - w) - 0.5, 0, 4)
    print(site, "median and probable error", median, pe)
    return np.array(
        [
            wt
            @ (np.exp(-0.5 * ((z - means) / sigmas) ** 2) / sigmas)
            / np.sqrt(2 * np.pi)
            for z in axis
        ]
    )


if __name__ == "__main__":
    hubble()
    cobe()
    arecibo()
    grid = np.linspace(0.5, 3, 201)
    save(
        "deflection",
        "arcsec,principe,sobral",
        grid,
        deflection("principe", grid),
        deflection("sobral", grid),
    )
