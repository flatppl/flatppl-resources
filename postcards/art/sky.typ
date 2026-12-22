#import "../drawing.typ": *

#let sand = ink("ffe6a4")
#let gold = ink("ffcb66")
#let stars = {
  for i in range(120) {
    let x = calc.rem(i * 83.43 + 17, 430)
    let y = calc.rem(i * i * 0.271 + i * 17.45, 80)
    if x > 209 or y < 10 {
      dot(x, y, 0.2 + 0.12 * calc.rem(i, 4), ink("bbd9e3"))
    }
  }
  for (x, y, r) in (
    (204, 16, 1.8),
    (230, 10, 1.5),
    (265, 33, 1.1),
    (255, 16, 2.1),
    (383, 32, 1.7),
    (400, 9, 2.5),
    (348, 15, 2.2),
    (175, 8, 1.5),
  ) {
    star(x, y, r, sand)
  }
}

#let sky(stops) = {
  bar(-9, -9, 438, 119, ink(stops.first().last()))
  for j in range(1, stops.len()) {
    let (a, start) = stops.at(j - 1)
    let (b, end) = stops.at(j)
    for i in range(a, b) {
      let t = (i - a) / (b - a)
      let color = color.mix((rgb(start), 1 - t), (rgb(end), t), space: rgb)
      shape(
        ((-10, i + 96), (278, i), (430, i), (430, i + 1.4), (278, i + 1.4), (-10, i + 97.4)),
        fill: if print { cmyk(color) } else { color },
      )
    }
  }
  stars
}

#let ridge(points, hex) = shape((..points, (430, 110), (-10, 110)), fill: ink(hex))
#let leaves(x, y, w, color) = {
  for i in range(0, w, step: 2) {
    let h = 2.4 + 1.8 * calc.sin(i * 2.3)
    shape(
      ((x + i - 2, y + 2), (x + i, y - h), (x + i + 1, y), (x + i + 3, y - h / 2), (x + i + 4, y + 2)),
      fill: color,
    )
  }
}
