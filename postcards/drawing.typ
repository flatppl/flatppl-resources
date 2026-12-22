// The art and plots share an origin at the top left of the trimmed A6 card.
// Coordinates are in points. Keep the QR and fine type on the black plate.
#let print = sys.inputs.at("format", default: "a6") != "a6"
#let ink(hex) = if print { cmyk(rgb(hex)) } else { rgb(hex) }
#let k = cmyk(0%, 0%, 0%, 100%)
#let navy = ink("172d43")
#let sans = "Liberation Sans"
#let serif = "Libertinus Serif"
#let pad = 3mm
#let width = 148mm
#let height = 105mm
#let pt(x) = x * 1pt
#let at(x, y, body) = place(top + left, dx: pt(x), dy: pt(y), body)
#let label(x, y, body, size: 9, fill: k, bold: false, track: 0, font: sans, italic: false, anchor: left) = {
  let words = text(
    size: pt(size),
    font: font,
    fill: fill,
    weight: if bold { "bold" } else { "regular" },
    style: if italic { "italic" } else { "normal" },
    tracking: pt(track),
    top-edge: "baseline",
    bottom-edge: "baseline",
    body,
  )
  let offset = if anchor == center { 210 } else if anchor == right { 420 } else { 0 }
  at(x - offset, y, box(width: 420pt, align(anchor, words)))
}
#let bar(x, y, w, h, fill) = at(x, y, rect(width: pt(w), height: pt(h), fill: fill, stroke: none))
#let dot(x, y, r, fill, stroke: none) = at(x - r, y - r, circle(radius: pt(r), fill: fill, stroke: stroke))
#let oval(x, y, rx, ry, fill, stroke: none) = at(x - rx, y - ry, ellipse(
  width: pt(2 * rx),
  height: pt(2 * ry),
  fill: fill,
  stroke: stroke,
))
#let point(xy) = (pt(xy.first()), pt(xy.last()))
#let segment(x, y, u, v, color, weight: 0.6) = at(0, 0, line(
  start: (pt(x), pt(y)),
  end: (pt(u), pt(v)),
  stroke: pt(weight) + color,
))
#let shape(points, fill: none, stroke: none) = at(0, 0, curve(
  curve.move(point(points.first())),
  ..points.slice(1).map(p => curve.line(point(p))),
  fill: fill,
  stroke: stroke,
))
#let star(x, y, size, color) = shape(
  range(8).map(i => {
    let r = if calc.odd(i) { 0.22 } else { 1 }
    (x + 0.8 * size * r * calc.cos(i * 45deg), y + 1.15 * size * r * calc.sin(i * 45deg))
  }),
  fill: color,
)
