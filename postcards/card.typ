#import "drawing.typ": *
#import "back.typ": back
#import "front.typ": front

#let cards = json("cards.json")
#let id = sys.inputs.id
#let format = sys.inputs.at("format", default: "a6")
#let sheet = format == "a4"
#let ids = if sheet {
  let pair = cards.keys().filter(key => cards.at(key).sheet == id).rev()
  if pair.len() == 1 { pair * 2 } else { pair }
} else { (id,) }
#let title = ids.dedup().map(key => cards.at(key).title).join(" and ")
#set document(title: "Greetings from " + title + " | FlatPPL")
#set page(
  width: if sheet { 210mm } else { width },
  height: if sheet { 297mm } else { height },
  margin: 0pt,
  bleed: if format == "bleed" { pad } else { 0pt },
)
#set text(font: sans, size: 9pt, fill: k)
#set par(leading: 0pt, spacing: 0pt)

#for key in ids.dedup() {
  let name = cards.at(key).model + ".flatppl"
  pdf.attach(
    "/" + name,
    read("models/" + name, encoding: none),
    mime-type: "text/plain",
    relationship: "supplement",
  )
}
#pdf.attach(
  "/MODEL-LICENSE.txt",
  read("../cheatsheets/examples/LICENSE.txt", encoding: none),
  mime-type: "text/plain",
)

#let marks = {
  for dx in (-1, 1) {
    for dy in (-1, 1) {
      let x = if dx == 1 { width } else { 0pt }
      let y = if dy == 1 { height } else { 0pt }
      for (u, v) in ((dx, 0), (0, dy)) {
        place(line(start: (x + u * 4mm, y + v * 4mm), end: (x + u * 8mm, y + v * 8mm), stroke: 0.38pt + k))
      }
    }
  }
}

#let sheet-notes = {
  place(center + top, dy: 12mm, [Print at 100% on both sides. Flip on the long edge.])
  place(center + top, dy: 18mm, [Cut at the marks on this side for two A6 cards.])
  place(center + top, dy: 280mm, line(length: 50mm, stroke: 0.5pt + k))
  for x in (80mm, 130mm) { place(dx: x, dy: 278.7mm, line(end: (0pt, 2.6mm), stroke: 0.5pt + k)) }
  place(center + top, dy: 283mm, [50 mm at actual size])
}

#for face in ("front", "back") {
  if face == "back" { pagebreak() }
  if sheet and face == "front" { sheet-notes }
  for (i, key) in ids.enumerate() {
    let card = cards.at(key)
    let x = if sheet { 31mm } else { 0pt }
    let y = if sheet { 34.5mm + i * 123mm } else { 0pt }
    place(dx: x, dy: y, box(width: width, height: height, {
      if face == "front" {
        front(card)
        if sheet { marks }
      } else {
        back(card, key.split("-").last())
      }
    }))
  }
}
