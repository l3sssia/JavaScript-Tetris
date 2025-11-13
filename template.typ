#let project(title: "", authors: (), date: none, body) = {
  // Set the document's basic properties.
  set document(author: authors.map(a => a.name), title: title)
  set page(numbering: "1", number-align: center)
  set text(font: "New Computer Modern", lang: "ru")
  show math.equation: set text(weight: 400)

  // Title row.
  align(center)[
    #block(text(weight: 700, 1.75em, title))
    #v(1em, weak: true)
    #date
  ]

  // Author information.
  pad(
    top: 0.5em,
    bottom: 0.5em,
    x: 2em,
    grid(
      columns: (1fr,) * calc.min(3, authors.len()),
      gutter: 1em,
      ..authors.map(author => align(center)[
        *#author.name* \
        #author.postal
      ]),
    ),
  )

  // Main body.
  set par(justify: true)
  show math.ast: it => math.dot

  set ref(supplement: it => {
  if it.func() == heading {
    "Chapter"
  } else {
    "Statement"
  }
  })

  body
}

// Basic abbreviations

#let CE = emph[*Counterexample*]

// Code
#let code(c) = {
  block(
    fill: luma(230),
    inset: 8pt,
    radius: 4pt,
    width: 100%,
    c
  )
}

// Code
#let numbered_code(c) = {

  show raw.where(block: true): code => {
  show raw.line: line => {
    text(fill: gray)[#line.number]
    h(1em)
    line.body
  }
  code
}

  block(
    fill: luma(230),
    inset: 8pt,
    radius: 4pt,
    width: 100%,
    c
  )
}

//Problems and questions
#let question(number, assignment, content) = {
    [#rect(width:100%, stroke: luma(150))[#table(rows:2, stroke: none)[#heading(level:2)[#number]][#assignment]] \ #content]
}

#let pair(x, y) = {$angle.l #x, #y angle.r$}

#let divs(x, y) = {$(#x space dots.v space #y)$}

#let emptysett = text(font: "Comic Sans MS")[∅]

#show math.emptyset: emptysett

#let problem(number, type, ..content) = {
    return block[
        #line(length: 100%)

        #heading[#type #number:]

        #content.at(0)

        #line(length: 100%)

        #content.at(1)
  ]
}

#let better-enum(..args) = {
  let items = args.pos().map(item => [
    #block(breakable: true)[#sym.zws#[#box(sym.zws)<_BE-align-marker>]#item]<_BE-item-box>
  ])
  enum(..items, ..args.named(), numbering: (..i) => {
    let format = args.named().at("numbering", default: "1.")
    context {
      let here = here()
      let b1 = query(selector(<_BE-align-marker>).after(here)).first()
      let b2 = query(selector(<_BE-item-box>).after(here)).first()
      let h = measure(b1).height
      let dy = b1.location().position().y - b2.location().position().y - h
      move(numbering(format, ..i), dy: dy)
    }
  })
}

#let listingscode(
    caption: none,             // content of caption bubble (string, none)
    bgcolor: rgb("#fefae0"),   // back ground color (color)
    strokecolor: 1pt + maroon, // frame color (color)
    hlcolor: auto,             // color to use for highlighted lines (auto, color)
    width: 100%,
    radius: 3pt,
    inset: 5pt,
    numbers: false,            // show line numbers (boolean)
    stepnumber: 1,             // only number lines divisible by stepnumber (integer)
    numberfirstline: false,    // if the firstline isn't divisible by stepnumber, force it to be numbered anyway (boolean)
    numberstyle: auto,         // style function to apply to line numbers (auto, style)
    firstnumber: 1,            // number of the first line (integer)
    highlight: none,           // line numbers to highlight (none, array of integer)
    content
) = {
    if type(hlcolor) == "auto" {
        hlcolor = bgcolor.darken(10%)
    }
    if type(highlight) == "none" {
        highlight = ()
    }
    block(
        width: width,
        fill: bgcolor,
        stroke: strokecolor,
        radius: radius,
        inset: inset,
        clip: false,
        {
            // Draw the caption bubble if a caption was set
            if caption != none {
                // style(styles => {
                //     let caption_block = block(width: auto,
                //             inset: inset,
                //             radius: radius,
                //             fill: bgcolor,
                //             stroke: strokecolor,
                //             h(.5em) + caption + h(.5em))
                //     place(
                //         top + left,
                //         dx: 0em,
                //         dy: -(measure(caption_block, styles).height / 2 + inset),
                //         caption_block 
                //     )
                // })
                // skip some vertical space to avoid the caption overlapping with
                // the beginning of the content
                v(.6em)
            }

            let (columns, align, make_row) = {
                if numbers {
                    // line numbering requested
                    if type(numberstyle) == "auto" {
                        numberstyle = text.with(style: "italic", 
                                                slashed-zero: true, 
                                                size: .6em)
                    }
                    ( ( auto, 1fr ),
                      ( right + horizon, left ),
                      e => {
                        let (i, l) = e
                        let n = i + firstnumber
                        let n_str = if (calc.rem(n, stepnumber) == 0) or (numberfirstline and i == 0) { numberstyle(str(n)) } else { none }
                        (n_str + h(.5em), raw(lang: content.lang, l))
                      }
                    )
               } else {
                    ( ( 1fr, ),
                      ( left, ),
                      e => {
                        let (i, l) = e
                        raw( lang:content.lang, l)
                      }
                    )
                }
            }
            table(
                stroke:none,
                columns: columns,
                rows: (auto,),
                gutter: 0pt,
                inset: 2pt,
                align: (col, _) => align.at(col),
                fill: (c, row) => if (row / 2 + firstnumber) in highlight { hlcolor } else { none },
                ..content
                    .text
                    .split("\n")
                    .enumerate()
                    .map(make_row)
                    .flatten()
                    .map(c => if c.has("text") and c.text == "" { v(1em) } else { c })
            )
        }
    )
}

