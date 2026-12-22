#import "drawing.typ": *

// Trace each run of dark modules once, with five blank modules on each side.
#let stamp(qr, accent) = {
  let size = 190pt
  let pitch = size / (qr.rows.len() + 10)
  let frame = size + 4pt
  link(qr.link, box(width: frame, height: 212pt)[
    #place(rect(width: frame, height: frame, fill: accent, stroke: none))
    #for n in range(32) {
      let d = frame * n / 31
      for (x, y) in ((d, 0pt), (d, frame), (0pt, d), (frame, d)) {
        place(dx: x - 1.65pt, dy: y - 1.65pt, circle(radius: 1.65pt, fill: white, stroke: none))
      }
    }
    #place(dx: 2pt, dy: 2pt, rect(width: size, height: size, fill: white, stroke: none))
    #let inset = 2pt + 5 * pitch
    #for (i, row) in qr.rows.enumerate() {
      let runs = row
        .matches(regex("1+"))
        .map(m => (
          curve.move((pitch * m.start, 0pt)),
          curve.line((pitch * m.end, 0pt)),
        ))
      place(dx: inset, dy: inset + pitch * (i + 0.5), curve(..runs.join(), stroke: (
        paint: k,
        thickness: pitch,
        cap: "butt",
      )))
    }
    #label(97, 209, "Scan to open the notebook", size: 9.5, bold: true, anchor: center)
  ])
}

#let back(card, year) = {
  let accent = ink(card.accent)
  let red = ink(card.red)
  let field(y, s) = label(18, y, s, size: 8.15, fill: accent, bold: true, track: 0.72)
  let body(y, s) = label(18, y, s, size: 11.25, font: serif)
  let formula(y, s, size: 12) = label(18, y - 6, s, size: size, font: serif)
  let site = if card.model == "cobe" { "COBE / FIRAS" } else { upper(card.title) }
  label(18, 27, "FlatPPL", size: 13, bold: true, fill: navy)
  label(401, 27, site + "    •    " + year, size: 8.5, fill: red, bold: true, track: 1.24, anchor: right)
  segment(18, 35, 401, 35, navy, weight: 0.85)
  for (i, part) in card.message.split("\n").enumerate() {
    label(
      18,
      61 + i * 19,
      part,
      size: if card.model == "hubble" { 19 } else { 17 },
      font: serif,
      italic: true,
      bold: true,
      fill: red,
    )
  }

  if card.model == "hubble" {
    body(81, "In 1929, Hubble reported an")
    body(95, "expansion rate of 465 ± 50 km/s/Mpc.")
    field(119, "THE MODEL")
    formula(139, $v_i tilde.op cal(N)(H d_i + bold(n)_i ⋅ bold(u), sigma^2)$)
    formula(157, $H tilde.op cal(N)(0,1000^2) quad u_j tilde.op cal(N)(0,500^2)$, size: 10.1)
    formula(175, $sigma ~ "Exponential"("rate" = 1 slash 400)$, size: 11)
    label(18, 192, "Velocity in km/s, distance in Mpc", size: 8.6)
    field(219, "POSTERIOR MEAN ± 1σ")
    label(18, 243, "H = (463 ± 59) km/s/Mpc", font: serif, size: 15.3, bold: true)
  } else if card.model == "cobe" {
    body(81, "Fixsen et al. found 2.717 ± 0.007 K")
    body(95, "from the CMB dipole spectrum.")
    field(118, "THE MODEL")
    formula(138, $bold(D) tilde.op cal(N)(A B'(T), Sigma)$)
    formula(156, $T ~ "Uniform"(2 thin "K", 4 thin "K")$)
    formula(174, $ln(A slash (3 thin "mK")) tilde.op cal(N)(0,1)$)
    formula(192, $T_"CMB" divides T tilde.op cal(N)(T, (6 thin "mK")^2)$)
    field(219, "POSTERIOR MEAN ± 1σ")
    formula(244, $T_"CMB" = (2.715 plus.minus 0.007) thin "K"$, size: 14.6)
  } else if card.model == "arecibo" {
    body(101, "Each orbit of the Hulse-Taylor")
    body(115, "pulsar takes a little less time.")
    field(135, "TIME OF CLOSEST APPROACH")
    formula(155, $t_n tilde.op cal(N)(a + b n + c n^2, sigma_n^2)$)
    field(177, "PERIOD CHANGE  /  ±2σ")
    body(194, "Picoseconds per second")
    for (y, name, value) in ((216, "1989 paper", "−2.427 ± 0.026"), (237, "FlatPPL", "−2.432 ± 0.067")) {
      label(18, y, name, size: 9.4, bold: true)
      label(193, y, value, font: serif, size: 13, bold: true, anchor: right)
    }
  } else if card.model == "principe" {
    body(101, "During the eclipse, stars appeared")
    body(115, "a little farther from the Sun.")
    field(135, "LIGHT DEFLECTION")
    formula(155, $alpha(r) = alpha_"limb" R_(⊙) slash r$, size: 13)
    field(177, "ARCSECONDS  /  ± PROBABLE ERROR")
    label(18, 195, "Site", bold: true, fill: navy)
    label(119, 195, "1920 paper", bold: true, fill: navy, anchor: right)
    label(195, 195, "FlatPPL", bold: true, fill: navy, anchor: right)
    for (y, name, published, fit) in (
      (216, "Príncipe", "1.61 ± 0.30", "1.590 ± 0.225"),
      (237, "Sobral", "1.98 ± 0.12", "2.016 ± 0.070"),
    ) {
      label(18, y, name, size: 9.2, bold: true)
      label(119, y, published, font: serif, size: 11.5, anchor: right)
      label(195, y, fit, font: serif, size: 11.5, bold: true, anchor: right)
    }
  }
  at(207.5, 42, stamp(json("qr/" + card.model + ".json"), accent))
  segment(18, 263, 401, 263, navy, weight: 0.7)
  label(18, 278, card.paper, size: 8.05)
  let doi = "doi.org/" + card.doi
  label(401, 278, link("https://" + doi, doi), size: 8.05, anchor: right)
}
