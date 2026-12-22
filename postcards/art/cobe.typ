#import "../drawing.typ": *
#import "sky.typ": gold, sand

#let satellite = {
  for side in (-1, 1) {
    for j in range(3) {
      let x = (15 + j * 19) * side
      let u = x + 18 * side
      let edge(x) = 0.027 * (calc.abs(x) - 12)
      let low(x) = 23 + 0.06 * (calc.abs(x) - 12)
      shape(
        ((x, edge(x)), (u, edge(u)), (u, low(u)), (x, low(x)), (x, edge(x))),
        fill: ink("132657"),
        stroke: 0.9pt + white,
      )
      for i in range(1, 5) {
        let v = i / 5
        segment(
          x,
          edge(x) * (1 - v) + low(x) * v,
          u,
          edge(u) * (1 - v) + low(u) * v,
          ink("719dd5"),
          weight: 0.42,
        )
      }
      for i in range(1, 4) {
        let v = x + side * 4.5 * i
        segment(v, edge(v), v, low(v), ink("719dd5"), weight: 0.42)
      }
    }
  }
  segment(0, 22, 0, 37, ink("ffc990"), weight: 1.55)
  dot(0, 37, 1.25, gold)
  shape(((-18, -5), (18, -5), (18, 20), (6, 26), (-10, 26), (-18, 20)), fill: ink("9cc2d4"))
  shape(((-18, -3), (-10, -2), (-10, 26), (-18, 20)), fill: ink("475888"))
  shape(((6, -4), (18, -5), (18, 20), (6, 26)), fill: ink("fae8c6"))
  for n in range(5) {
    let h = 4.5 + n * 4.1
    segment(-7, h, 3, h + 0.5, navy, weight: 1.3)
    segment(8, h + 0.15, 16, h - 3, ink("776986"), weight: 1.2)
    segment(-16, h - 3, -12, h - 0.8, ink("c9dfe7"))
  }
  let rim(t) = (33.4 * t, -22 + 7.7 * calc.sqrt(1 - t * t))
  let base(t) = (18.9 * t, -0.8 + 5 * calc.sqrt(1 - t * t))
  let facets = (
    "5f384d",
    "7f4245",
    "9d4f46",
    "c6673c",
    "ee8640",
    "ffbc4b",
    "ffe090",
    "f59a37",
    "f9bd45",
    "fff0ad",
    "ffdb71",
    "ffeab4",
  )
  for (i, col) in facets.enumerate() {
    let (a, b) = (i / 6 - 1, (i + 1) / 6 - 1)
    shape((rim(a), rim((a + b) / 2), rim(b), base(b), base((a + b) / 2), base(a)), fill: ink(col))
    segment(..rim(a), ..base(a), gold, weight: 0.42)
  }
  oval(0, -22, 33.4, 7.7, ink("677698"), stroke: 1pt + sand)
  oval(1, -22.4, 29.3, 6.35, ink("acc9da"))
  for x in (-25, -19, -12, 14, 21, 26) {
    segment(x, -22 - 6.5 * calc.sqrt(1 - x * x / 900), x * 0.78, -19, ink("6382a6"))
  }
  oval(0, -20, 15, 3.8, ink("365879"))
  for x in (-16, 16) {
    oval(x, -21.5, 3.8, 1.7, ink("40325a"))
    for j in (-1, 1) { dot(x + 1.45 * j, -22.9, 0.98, navy, stroke: 0.44pt + gold) }
  }
  bar(-9, -24, 18, 5, ink("dae5dc"))
  oval(0, -19.7, 9, 2.4, ink("dae5dc"))
  oval(0, -24, 9, 2.55, white)
  oval(2, -24.4, 2.85, 1.06, navy)
  oval(-3.4, -23.25, 2.1, 0.68, navy)
}

#let orbit = {
  bar(-9, -9, 438, 120, ink("171735"))
  let edge(x) = 74.4 + 0.000285 * (x - 372) * (x - 372)
  for (y, col) in (
    (-8, "34265a"),
    (-5.3, "694579"),
    (-3.2, "dc5c78"),
    (-1.6, "ffa172"),
    (0, "ffe6ae"),
    (1.3, "a7e6ee"),
    (3.6, "5dbbd9"),
    (7, "3a8bc4"),
    (12, "265192"),
    (19, "283579"),
    (26, "132657"),
  ) {
    shape(((-10, 110), ..range(-10, 436, step: 4).map(x => (x, edge(x) + y)), (435, 110)), fill: ink(col))
  }
  for (x, w, y, h, col) in (
    (78, 53, 4, 0.75, "e4e5dc"),
    (146, 41, 7, 0.8, "b1d7df"),
    (161, 86, 7, 1.9, "cde7ea"),
    (215, 51, 9, 1, "eddec8"),
    (261, 38, 5, 0.9, "e0f2f1"),
    (310, 55, 9, 0.8, "d4edef"),
    (367, 80, 9, 1, "d9dfee"),
    (191, 88, 16, 1.6, "93c6e5"),
    (222, 28, 21, 1, "95c8da"),
    (267, 65, 11, 0.95, "8dc1de"),
    (336, 40, 26, 1, "629dd1"),
    (372, 75, 17, 2, "95c8da"),
  ) {
    let cloud = (
      (0, 0),
      (0.23, -0.33),
      (0.52, -0.37),
      (0.64, -1),
      (0.91, -0.62),
      (1, 0),
      (0.56, 0.08),
      (0.44, 0.57),
      (0.16, 0.3),
    )
    shape(cloud.map(((u, v)) => (x + u * w, edge(x + u * w) + y + v * h)), fill: ink(col))
  }
  at(0, 0, curve(
    curve.move((105pt, 118pt)),
    curve.cubic((162pt, 94pt), (208pt, 80pt), (268pt, 62pt)),
    curve.cubic((321pt, 46pt), (378pt, 18pt), (446pt, -22pt)),
    stroke: 0.62pt + ink("c58b9b"),
  ))
  at(305, 44, rotate(-14deg, origin: top + left, box(width: 0pt, height: 0pt, satellite)))
}
