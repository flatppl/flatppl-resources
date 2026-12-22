#import "drawing.typ": *

#let grid = ink("c1cdcb")
#let axis = ink("819a92")
#let numbers(file) = csv("figures/" + file + ".csv").slice(1).map(row => row.map(float))
#let tick(x, y, value, anchor: center) = label(x, y, str(value), size: 8.7, anchor: anchor)
#let scale(lo, hi, a, b) = v => a + (v - lo) / (hi - lo) * (b - a)

#let axes(x, y, xs, ys, title, caption, xtitle, red, left-edge: 46) = {
  label(18, 124, title, bold: true, size: 9.3)
  dot(173, 121, 2.4, k)
  label(180, 124, caption, size: 8.6)
  let dx = if caption == "Objects" { 229 } else { 302 }
  segment(dx, 121, dx + 16, 121, red, weight: 1.8)
  label(dx + 22, 124, "Posterior mean", size: 8.6)
  for v in ys {
    segment(left-edge, y(v), 400, y(v), grid, weight: 0.5)
    tick(left-edge - 6, y(v) + 2.7, v, anchor: right)
  }
  for t in xs {
    segment(x(t), 138, x(t), 254, grid, weight: 0.5)
    tick(x(t), 265, t)
  }
  segment(left-edge, y(0), 400, y(0), axis, weight: 0.7)
  let origin = if xs.first() == 0 { x(0) } else { left-edge }
  segment(origin, 138, origin, 254, axis, weight: 0.7)
  label(218, 280, xtitle, size: 9.3, bold: true, anchor: center)
}
#let points(data, x, y, radius: 2.2) = {
  for row in data {
    let (a, b) = (x(row.first()), y(row.at(1)))
    if row.len() == 3 {
      let e = calc.abs(b - y(row.at(1) + row.last()))
      if e > radius {
        segment(a, b - e, a, b + e, k)
        for t in (b - e, b + e) { segment(a - 1.5, t, a + 1.5, t, k) }
      }
    }
    dot(a, b, radius, k, stroke: 0.5pt + white)
  }
}
#let density(data, column, x, base, height, center, half, color, shade) = {
  let peak = calc.max(..data.map(row => row.at(column)))
  let trace = data.map(row => (x(row.first()), base - height * row.at(column) / peak))
  let band = trace.filter(p => x(center - half) <= p.first() and p.first() <= x(center + half))
  shape(((band.first().first(), base), ..band, (band.last().first(), base)), fill: shade)
  shape(trace, stroke: 1.28pt + color)
  segment(trace.first().first(), base, trace.last().first(), base, axis)
}

#let hubble(red) = {
  let x = scale(-0.05, 2.08, 46, 400)
  let y = scale(-145, 1220, 254, 138)
  axes(
    x,
    y,
    (0, 0.5, 1, 1.5, 2),
    range(0, 1201, step: 300),
    "Corrected velocity (km/s)",
    "Objects",
    "Distance (Mpc)",
    red,
  )
  let shade = ink("aed8c6")
  bar(344, 118, 13, 7, shade)
  label(362, 124, "±1σ", size: 8.6)
  let (mean, sd) = (462.94567, 58.54256)
  shape(((x(0), y(0)), (x(2.07), y(2.07 * (mean + sd))), (x(2.07), y(2.07 * (mean - sd)))), fill: shade)
  segment(x(0), y(0), x(2.07), y(2.07 * mean), red, weight: 1.65)
  points(numbers("hubble"), x, y, radius: 2.7)
}

#let cobe(red, accent) = {
  let x = scale(0, 22, 46, 400)
  let y = scale(-110, 1790, 254, 138)
  axes(
    x,
    y,
    (0, 5, 10, 15, 20),
    (0, 400, 800, 1200, 1600),
    "Dipole intensity (kJy/sr)",
    "FIRAS channels",
    [Wavenumber (cm#super[−1])],
    red,
  )
  shape(numbers("spectrum").map(((w, v)) => (x(w), y(v))), stroke: 1.75pt + red)
  points(numbers("cobe"), x, y)
  let temp = numbers("temperature")
  let t = scale(temp.first().first(), temp.last().first(), 260, 398)
  let shade = ink("cbc7f1")
  bar(255, 135, 146, 60, white)
  label(260, 144, "CMB temperature (K)", size: 8.2, bold: true, fill: navy)
  bar(363, 138, 10, 6, shade)
  label(377, 144, "±1σ", size: 8.2)
  density(temp, 1, t, 182, 32, 2.71517608, 0.00691762, accent, shade)
  segment(t(2.71517608), 150, t(2.71517608), 182, accent)
  for v in ("2.700", "2.715", "2.730") {
    segment(t(float(v)), 182, t(float(v)), 185, axis)
    label(t(float(v)), 193, v, size: 7.9, anchor: center)
  }
}

#let arecibo(red, accent) = {
  let x = scale(1974.42, 1989, 37, 400)
  let y = scale(-8.81, 0.79, 254, 138)
  axes(
    x,
    y,
    range(1975, 1990, step: 2),
    (0, -2, -4, -6, -8),
    "Shift in closest approach (s)",
    "Arecibo timings",
    "Year",
    red,
    left-edge: 37,
  )
  let timings = numbers("arecibo")
  let start = timings.first().first()
  let span = timings.last().first() - start
  shape(
    range(121).map(i => (x(start + span * i / 120), y(-8.2216672 * calc.pow(i / 120, 2)))),
    stroke: 1.9pt + red,
  )
  points(timings, x, y)
  bar(55, 187, 172, 54, white)
  segment(60, 191, 60, 235, ink("f06d66"), weight: 1.5)
  label(68, 205, "8.22 seconds early", size: 16.5, bold: true, italic: true, font: serif, fill: accent)
  label(68, 220, "by 1988, compared with a clock", size: 8.7)
  label(68, 231, "set to their 1974 orbital period.", size: 8.7)
}

#let principe(red, accent) = {
  label(18, 124, "The Príncipe star field", bold: true, size: 9.5)
  label(191, 124, "Deflection at the Sun’s edge", bold: true, size: 9.5)
  // Table I, stars on plates X and W. A coordinate unit is 50 arcminutes.
  let stars = (
    (-1.261, -0.160, -0.30, 0.01),
    (-0.160, -1.107, -0.31, -0.38),
    (0.334, 0.472, -0.21, 0.70),
    (0.348, 0.360, -0.28, 0.81),
    (0.587, 1.099, 0.01, 0.41),
    (0.860, 1.321, 0.07, 0.34),
  )
  let x(v) = 85.5 - v * 44.6
  let y(v) = 205.6 - v * 44.6
  for u in (-1, 0, 1) {
    segment(x(u), 136, x(u), 267, grid, weight: 0.5)
    segment(20, y(u), 156, y(u), grid, weight: 0.5)
  }
  let (a, b) = (x(0.555), y(-0.25))
  for r in (31.5, 22) { dot(a, b, r, none, stroke: 0.5pt + grid) }
  dot(a, b, 13.4, navy, stroke: 1.4pt + ink("f9d488"))
  label(a, b + 2.55, "Sun", size: 8, fill: white, bold: true, anchor: center)
  for (u, v, du, dv) in stars {
    segment(x(u), y(v), x(u + du / 3), y(v + dv / 3), red, weight: 0.8)
  }
  for (u, v, du, dv) in stars {
    dot(x(u), y(v), 1.6, white, stroke: 0.9pt + accent)
    star(x(u + du / 3), y(v + dv / 3), if 0.33 < u and u < 0.35 { 1.94 } else { 2.92 }, red)
  }
  segment(173, 134, 173, 267, grid)
  label(87, 280, "GR shifts × 1,000", size: 8.8, fill: navy, bold: true, anchor: center)
  let x = scale(0.5, 3, 191, 400)
  for v in (0.5, 1, 1.5, 2, 2.5, 3) {
    segment(x(v), 139, x(v), 251, grid, weight: 0.5)
    tick(x(v), 263, v)
  }
  let densities = numbers("deflection")
  density(densities, 1, x, 193, 41, 1.590, 0.225, accent, ink("b2dfd7"))
  density(densities, 2, x, 251, 41, 2.016, 0.070, red, ink("ffd7ad"))
  label(196, 162, "Príncipe", bold: true, fill: accent)
  label(196, 220, "Sobral", bold: true, fill: red)
  at(x(1.75), 144, line(end: (0pt, 107pt), stroke: (paint: navy, thickness: 0.88pt, dash: "dashed")))
  label(x(1.75), 140, "GR prediction   1.75", size: 8.55, bold: true, fill: navy, anchor: center)
  label(295, 280, "Posterior by site (arcseconds)", size: 8.8, bold: true, fill: navy, anchor: center)
}
