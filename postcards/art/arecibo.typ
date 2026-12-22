#import "../drawing.typ": *
#import "sky.typ": *

#let arecibo = {
  sky(((8, "171839"), (60, "65416d"), (79, "d2576d"), (98, "ffb577")))
  let orbit(a, t) = (
    299 + 30 * a * calc.cos(t) - 4 * calc.sin(t),
    19.2 - 5.67 * a * calc.cos(t) - 8.6 * calc.sin(t),
  )
  for (a, theta, r, hex) in ((1.48, 183deg, 4.1, "77d5ff"), (1.05, 3deg, 3.45, "ff9270")) {
    let light = ink(hex)
    shape(range(121).map(i => orbit(a, 3deg * i)), stroke: 0.48pt + light)
    let (x, y) = orbit(a, theta)
    dot(x, y, 1.9 * r, ink(if a > 1.2 { "46395e" } else { "452b44" }))
    dot(x, y, r, light)
    dot(x, y, 0.76 * r, ink("fff6dd"))
    star(x, y, 1.95 * r, white)
  }
  ridge(
    (
      (-10, 96),
      (65, 100),
      (132, 97),
      (182, 75),
      (203, 71),
      (221, 61),
      (231, 60),
      (246, 72),
      (283, 60),
      (290, 54),
      (331, 64),
      (347, 53),
      (352, 50),
      (370, 58),
      (388, 49),
      (398, 48),
      (408, 55),
      (432, 40),
    ),
    "87466a",
  )
  ridge(
    (
      (-10, 99),
      (128, 102),
      (169, 90),
      (187, 83),
      (206, 65),
      (231, 76),
      (266, 69),
      (275, 72),
      (292, 69),
      (321, 65),
      (340, 74),
      (364, 66),
      (385, 76),
      (397, 67),
      (431, 55),
    ),
    "45365b",
  )
  ridge(
    (
      (-10, 106),
      (125, 106),
      (170, 91),
      (202, 94),
      (216, 83),
      (255, 75),
      (303, 72),
      (349, 76),
      (368, 68),
      (384, 66),
      (409, 55),
      (430, 50),
    ),
    "286272",
  )

  // The mesh of the spherical reflector.
  let dish(t, u) = (301 + 88 * t, 69 + 8 * t * t + u * 29 * (1 - t * t))
  let row(u) = range(-60, 61).map(i => dish(i / 60, u))
  for (i, col) in ("8299b0", "9cb6c3", "bfd2d5", "dcded9", "feedd1").enumerate() {
    shape((..row(i / 5), ..row((i + 1) / 5).rev()), fill: ink(col))
    shape(row(i / 5), stroke: 0.48pt + ink("69879b"))
  }
  for i in range(-14, 15) { segment(..dish(i / 15, 0), ..dish(i / 15, 1), ink("587995"), weight: 0.46) }
  shape(row(0), stroke: 0.75pt + sand)
  shape(row(1), stroke: 1.3pt + gold)

  // The original suspended platform and line feeds.
  for (x, y, foot, end) in ((223, 29, 79, 283), (386, 23, 76, 315), (353, 38, 69, 304)) {
    shape(((x - 1.6, y), (x + 1.6, y), (x + 3.1, foot), (x - 3.1, foot)), fill: navy)
    shape(((x + 0.5, y), (x + 1.6, y), (x + 3.1, foot), (x + 0.8, foot)), fill: ink("ffa774"))
    for v in range(y + 4, foot, step: 4) { segment(x - 1.35, v, x + 0.42, v + 1, ink("7f8da1"), weight: 0.5) }
    bar(x - 2.6, y - 1, 5.2, 1.65, sand)
    for d in (0, 2) {
      segment(x, y + d, if x == 223 { 147 } else { 458 }, 103 + d * 9, ink("c29baf"), weight: 0.47)
      at(0, 0, curve(
        curve.move(point((x, y + d))),
        curve.cubic(point(((x + end) / 2, 45 + d)), point((end, 47 + d)), point((end, 48 + d))),
        stroke: 0.6pt + sand,
      ))
    }
    segment(x, y, if x == 223 { 312 } else { 283 }, 49, ink("ffb9a5"), weight: 0.48)
  }
  shape(((279, 46), (314, 46), (322, 49), (319, 53), (283, 53)), fill: ink("292c4e"))
  for j in range(7) {
    let x = 281 + 5.4 * j
    segment(x, 47, x + 2.7, 51.4, sand)
    segment(x + 2.7, 51.4, x + 5.4, 47, ink("a2c0d2"))
  }
  segment(279, 46, 317, 46, sand, weight: 1.1)
  segment(283, 52, 319, 52, gold, weight: 1)
  bar(296, 41, 9, 4.7, ink("fdd4ad"))
  bar(302, 41, 4, 4.7, ink("855075"))
  segment(274, 59, 326, 50, ink("26263e"), weight: 3.4)
  segment(274, 58, 326, 49, gold, weight: 0.9)
  for (x, y) in ((285, 56.9), (317, 51.6)) {
    bar(x - 3, y - 1, 6, 6, ink("353856"))
    segment(x - 3, y, x + 3, y, sand, weight: 1.3)
    segment(x, y + 4, x + (301 - x) * 0.15, y + 14, navy, weight: 1.9)
  }
  ridge(
    (
      (-12, 86),
      (54, 91),
      (90, 88),
      (123, 95),
      (150, 93),
      (171, 86),
      (196, 72),
      (216, 76),
      (239, 88),
      (255, 94),
      (277, 99),
      (310, 101),
      (335, 97),
      (354, 93),
      (376, 84),
      (389, 77),
      (398, 70),
      (430, 58),
    ),
    "114555",
  )
  ridge(
    (
      (-12, 94),
      (35, 101),
      (86, 97),
      (121, 102),
      (156, 99),
      (194, 87),
      (243, 95),
      (265, 102),
      (317, 108),
      (351, 100),
      (373, 94),
      (397, 84),
      (432, 71),
    ),
    "0a303f",
  )
  leaves(185, 88, 26, ink("0a303f"))
  leaves(395, 82, 28, ink("0a303f"))
}
