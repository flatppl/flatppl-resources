#import "drawing.typ": *
#import "plots.typ" as plots
#import "art/arecibo.typ": arecibo
#import "art/principe.typ": principe
#import "art/cobe.typ": orbit
#import "art/hubble.typ": wilson

#let front(card) = {
  let red = ink(card.red)
  let accent = ink(card.accent)
  let (art, size, shadow, line-color) = (
    arecibo: (arecibo, 43, "75476c", "f06d66"),
    principe: (principe, 42, "1d656c", "ecaa45"),
    cobe: (orbit, 38, "693b74", "ff7668"),
    hubble: (wilson, 36, "174f55", "ff8051"),
  ).at(card.model)
  place(dx: -pad, dy: -pad, box(width: width + 2 * pad, height: 106pt + pad, clip: true, place(
    dx: pad,
    dy: pad,
    art,
  )))
  bar(-8.51, 105, 436.55, 2.2, ink(line-color))
  label(20, 27, "Greetings from", size: 17, font: serif, italic: true, bold: true, fill: ink("ffe6a4"))
  label(20.3, 65.6, card.title, size: size, font: serif, bold: true, fill: ink(shadow))
  label(19, 64, card.title, size: size, font: serif, bold: true, fill: ink("fffdf2"))
  label(20, 84, upper(card.date), size: 8.6, track: 1.32, bold: true, fill: ink("ffcb66"))
  if card.model == "arecibo" { plots.arecibo(red, accent) }
  if card.model == "cobe" { plots.cobe(red, accent) }
  if card.model == "hubble" { plots.hubble(red) }
  if card.model == "principe" { plots.principe(red, accent) }
}
