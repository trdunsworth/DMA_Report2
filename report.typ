// Simple numbering for non-book documents
#let equation-numbering = "(1)"
#let callout-numbering = "1"
#let subfloat-numbering(n-super, subfloat-idx) = {
  numbering("1a", n-super, subfloat-idx)
}

// Theorem configuration for theorion
// Simple numbering for non-book documents (no heading inheritance)
#let theorem-inherited-levels = 0

// Theorem numbering format (can be overridden by extensions for appendix support)
// This function returns the numbering pattern to use
#let theorem-numbering(loc) = "1.1"

// Default theorem render function
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  if full-title != "" and full-title != auto and full-title != none {
    strong[#full-title.]
    h(0.5em)
  }
  body
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)
        show figure.where(kind: kind): set figure(outlined: false)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}




#let article(
  title: none,
  subtitle: none,
  authors: none,
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  lang: "en",
  region: "US",
  font: none,
  fontsize: 11pt,
  title-size: 1.5em,
  subtitle-size: 1.25em,
  heading-family: none,
  heading-weight: "bold",
  heading-style: "normal",
  heading-color: black,
  heading-line-height: 0.65em,
  mathfont: none,
  codefont: none,
  linestretch: 1,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  lof: false,
  lof-title: none,
  lot: false,
  lot-title: none,
  doc,
) = {
  // Set document metadata for PDF accessibility
  set document(title: title, keywords: keywords)
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()
  set par(
    justify: true,
    leading: linestretch * 0.65em
  )
  set text(lang: lang,
           region: region,
           size: fontsize)
  set text(font: font) if font != none
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw: set text(font: codefont) if codefont != none

  set heading(numbering: sectionnumbering)

  show link: set text(fill: rgb(content-to-string(linkcolor))) if linkcolor != none
  show ref: set text(fill: rgb(content-to-string(citecolor))) if citecolor != none
  show link: this => {
    if filecolor != none and type(this.dest) == label {
      text(this, fill: rgb(content-to-string(filecolor)))
    } else {
      text(this)
    }
   }

  let has-title-block = title != none or (authors != none and authors != ()) or date != none or abstract != none
  if has-title-block {
    place(
      top,
      float: true,
      scope: "parent",
      clearance: 4mm,
      block(below: 1em, width: 100%)[

        #if title != none {
          align(center, block(inset: 2em)[
            #set par(leading: heading-line-height) if heading-line-height != none
            #set text(font: heading-family) if heading-family != none
            #set text(weight: heading-weight)
            #set text(style: heading-style) if heading-style != "normal"
            #set text(fill: heading-color) if heading-color != black

            #text(size: title-size)[#title #if thanks != none {
              footnote(thanks, numbering: "*")
              counter(footnote).update(n => n - 1)
            }]
            #(if subtitle != none {
              parbreak()
              text(size: subtitle-size)[#subtitle]
            })
          ])
        }

        #if authors != none and authors != () {
          let count = authors.len()
          let ncols = calc.min(count, 3)
          grid(
            columns: (1fr,) * ncols,
            row-gutter: 1.5em,
            ..authors.map(author =>
                align(center)[
                  #author.name \
                  #author.affiliation \
                  #author.email
                ]
            )
          )
        }

        #if date != none {
          align(center)[#block(inset: 1em)[
            #date
          ]]
        }

        #if abstract != none {
          block(inset: 2em)[
          #text(weight: "semibold")[#abstract-title] #h(1em) #abstract
          ]
        }
      ]
    )
  }

  if toc {
    let title = if toc_title == none {
      auto
    } else {
      toc_title
    }
    block(above: 0em, below: 2em)[
    #outline(
      title: title,
      depth: toc_depth,
      indent: toc_indent
    );
    ]
  }

  if lof {
    block(above: 0em, below: 2em)[
    #outline(title: lof-title, target: figure.where(kind: "quarto-float-fig"));
    ]
  }

  if lot {
    block(above: 0em, below: 2em)[
    #outline(title: lot-title, target: figure.where(kind: "quarto-float-tbl"));
    ]
  }

  doc
}

#set table(
  inset: 6pt,
  stroke: none
)
#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 1.25in,y: 1.25in,),
  numbering: "1",
  columns: 1,
)

#show: doc => article(
  title: [Lyon County ECC Sample Report],
  authors: (
    ( name: [Tony Dunsworth],
      affiliation: [Dunsworth, Mann, and Associates LLC],
      email: [] ),
    ),
  date: [2026-12-13],
  toc: true,
  toc_title: [Table of contents],
  toc_depth: 3,
  lof: true,
  lof-title: [Figures],
  lot: true,
  lot-title: [Tables],
  doc,
)

= Table of Contents
<table-of-contents>
== Executive & Management
<executive-management>
- #strong[#link(<introduction>)[Introduction]]
- #strong[#link(<executive-summary>)[Executive Summary]]
  - #link(<weekly-kpi-summary>)[Weekly KPI Summary]
  - #link(<key-insights>)[Key Insights]

== Data Quality & Foundations
<data-quality-foundations>
- #strong[#link(<data-cleaning>)[Data Cleaning]]
  - #link(<missing-values-analysis>)[Missing Values Analysis]

== Core Operational Analysis
<core-operational-analysis>
- #strong[#link(<exploratory-analysis>)[Exploratory Analysis]]
  - #link(<phone-summary>)[Phone Summary]
  - #link(<call-distribution-hour-by-day-of-week>)[Call Distribution: Hour by Day of Week]
  - #link(<distribution-of-service-calls-by-shift>)[Distribution of Service Calls by Shift]
  - #link(<cad-centric-analyses>)[CAD-centric Analyses]
    - #link(<priority-distribution>)[Priority Distribution]
    - #link(<agency-distribution>)[Agency/Discipline Distribution]
    - #link(<call-reception-distribution>)[Call Reception Distribution]
    - #link(<disposition-codes>)[Disposition Codes Analysis]
    - #link(<problem-type-top10>)[Problem Type Distribution]
    - #link(<call-taker-top10>)[Call Taker Performance]
    - #link(<time-on-phone>)[Time on Phone Analysis]
  - #link(<multi-week-performance-trends>)[Multi-Week Performance Trends]
    - #link(<trend-charts>)[Trend Charts]
    - #link(<dual-axis-trends>)[Dual-Axis Volume & Efficiency]
  - #link(<priority-level-efficiency-analysis>)[Priority-Level Efficiency Analysis]
  - #link(<call-type-complexity-analysis>)[Call Type Complexity Analysis]

== Strategic Analytics
<strategic-analytics>
- #strong[#link(<advanced-analytics--strategic-insights>)[Advanced Analytics & Strategic Insights]]
  - #link(<all-dispatcher-performance-analysis>)[All Dispatcher Performance Analysis]
    - #link(<automated-cad-null-summary>)[Automated/CAD-to-CAD/Null Dispatches]
    - #link(<workload-distribution>)[Workload Distribution]
  - #link(<staff-development-insights>)[Staff Development Insights]
    - #link(<top-performers-fastest-median-ttd>)[Top Performers]
    - #link(<development-opportunities-slowest-median-ttd>)[Development Opportunities]
  - #link(<automated-recommendations>)[Automated Recommendations]
    - #link(<recommendations-output>)[Priority Action Items]
  - #link(<process-improvement-opportunities>)[Process Improvement Opportunities]

== Detailed Time Metrics
<detailed-time-metrics>
- #strong[#link(<summary-statsitcs-and-analyses>)[Summary Statistics and Analyses]]
  - #link(<elapsed-time-summary-tabset>)[Elapsed Time Summary (Tabbed)]
    - #link(<overall>)[Overall]
    - #link(<by-agency>)[By Agency]
    - #link(<by-priority>)[By Priority]

== Discipline-Specific Analyses
<discipline-specific-analyses>
- #strong[#link(<discipline-analyses>)[Discipline Analyses]]
  - #link(<apd-analyses>)[APD Analyses]
    - #link(<apd-dow-distribution>)[Day of Week Distribution]
    - #link(<apd-hour-distribution>)[Hour of Day Distribution]
    - #link(<apd-reception-distribution>)[Call Reception Breakdown]
    - #link(<apd-problem-distribution>)[Problem Type Distribution]
  - #link(<afd-fire-analyses>)[AFD FIRE Analyses]
    - #link(<afd-fire-dow-distribution>)[Day of Week Distribution]
    - #link(<afd-fire-hour-distribution>)[Hour of Day Distribution]
    - #link(<afd-fire-reception-distribution>)[Call Reception Breakdown]
    - #link(<afd-fire-problem-distribution>)[Problem Type Distribution]
  - #link(<afd-ems-analyses>)[AFD EMS Analyses]
    - #link(<afd-ems-dow-distribution>)[Day of Week Distribution]
    - #link(<afd-ems-hour-distribution>)[Hour of Day Distribution]
    - #link(<afd-ems-reception-distribution>)[Call Reception Breakdown]
    - #link(<afd-ems-problem-distribution>)[Problem Type Distribution]

== Specialized Call Analyses
<specialized-call-analyses>
- #strong[#link(<additional-analyses>)[Additional Analyses]]
  - #link(<possible-service-delays>)[Possible Service Delays]
- #strong[#link(<high-priority-and-critical-calls>)[High-Priority and Critical Calls]]
  - #link(<high-priority-call-types>)[High-Priority Call Types]
  - #link(<high-priority-response-times>)[High-Priority Response Times]
- #strong[#link(<e-911-service-call-analyses>)[E-911 Service Call Analyses]]
  - #link(<e-911-call-response-summary>)[E-911 Call Response Summary]
  - #link(<e-911-call-breakdowns>)[E-911 Call Breakdowns]
  - #link(<non-9-1-1-call-breakdowns>)[Non 9-1-1 Call Breakdowns]
- #strong[#link(<topical-analyses>)[Topical Analyses]]
  - #link(<cardiac-arrest-calls-analysis>)[Cardiac Arrest Calls Analysis]
  - #link(<mental-health-analyses>)[Mental Health Analyses]
  - #link(<call-source-unrecorded>)[Call Source Unrecorded]
  - #link(<hybrid-call-takers>)[Hybrid Call Takers]

== Quality & Anomaly Detection
<quality-anomaly-detection>
- #strong[#link(<outlier-identification>)[Outlier Identification]]
  - #link(<critical-priority-outlier-alerts>)[Critical Priority Outlier Alerts]
  - #link(<general-outlier-analysis>)[General Outlier Analysis]
  - #link(<detailed-outliers-information>)[Detailed Outliers Information]
  - #link(<outlier-impact>)[Outlier Impact]
  - #link(<comparison-overall-vs-outlier-statistics>)[Comparison: Overall vs.~Outlier Statistics]

== Advanced Investigations
<advanced-investigations>
- #strong[#link(<correlation-studies>)[Correlation Studies]]

- #strong[#link(<time-to-queue-and-dispatch-scatter-analysis>)[Time to Queue and Dispatch Scatter Analysis]]

  - #link(<overall-ttq-vs-ttd-relationship>)[Overall TTQ vs TTD Relationship]
  - #link(<ttq-vs-ttd-by-discipline>)[TTQ vs TTD by Discipline]
  - #link(<ttq-vs-ttd-by-priority-level>)[TTQ vs TTD by Priority Level]
  - #link(<ttq-vs-ttd-for-9-1-1-calls>)[TTQ vs TTD for 9-1-1 Calls]
  - #link(<key-findings-summary>)[Key Findings Summary]

== Comparative Analysis
<comparative-analysis>
- #strong[#link(<comparisons>)[Comparisons]]
  - #link(<general-comparisons>)[General Comparisons]
  - #link(<outlier-comparisons>)[Outlier Comparisons]

== Forecasting
<forecasting>
- #strong[#link(<week-ahead-forecast>)[Week Ahead Forecast]]

== Synthesis
<synthesis>
- #strong[#link(<conclusion>)[Conclusion]]

= Week 28 from 19 Jul through 25 Jul 2026
<week-28-from-19-jul-through-25-jul-2026>
= Introduction
<introduction>
This is a #strong[sample] weekly report for week 28 covering the period starting 19 Jul 2026 through 25 Jul 2026. This report will include different types of analyses that we can provide to your center based on your CAD event and phone data. Each of the analyses we're demonstrating in this 'report' is designed to be pertinent to different levels of operations and management. #emph[The data for this report is synthetic and does not reflect actual events or call volumes for Lyon County, Kansas. Any resemblence to actual events or call volumes is purely coincidental] #strong[However, the geographic information, such as addresses, are actual addresses from #link("https://www.openstreetmap.org/")[OpenStreetMap]. This is an open-source, publicly available, geographic dataset.]

For the week reported here, there were a total of 1361 calls for service.

= Executive Summary
<executive-summary>
== Weekly KPI Summary
<weekly-kpi-summary>



