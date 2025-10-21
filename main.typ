#import "@preview/charged-ieee:0.1.4": ieee

#set text(lang: "gb")

#show: ieee.with(
  title: [Why do all the new networks suck?],
  abstract: [
    Over the past three years, Viridithas has used neural networks for position evaluation.
    Successive networks have reliably improved in quality due to the combination of architecture
    improvement, model scale, data quality, and dataset size. Unfortunately, since
    #datetime(year: 2025, month: 5, day: 18).display() this has ceased to occur.
    The best network so far, DELENDA, has stood unbeaten since its creation.
    We attempt to determine why.
  ],
  authors: (
    (
      name: "affinelytyped",
      department: [Idiot-in-Command],
      organization: [Viridithas Development Effort],
      location: [Edinburgh, Scotland],
    ),
  ),
  index-terms: ("Chess", "NNUE", "Game AI", "Incompetence", "Despair"),
  figure-supplement: [Fig.],
)

#outline()

= Introduction
Networks since DELENDA have ranged in quality from almost-as-good to absolutely terrible. Some
newer networks like VENGEANCE#super[#datetime(year: 2025, month: 6, day: 9).display()] and
RETROCHRON#super[#datetime(year: 2025, month: 6, day: 10).display()] have beaten DELENDA in
fixed-nodes tests#footnote[SPRT tests wherein each move is decided using a small, fixed budget
  of evaluations, in this case 25,000.], but fail in tests under real time controls. Other networks
that have very similar training pipelines to DELENDA, given significant quantities of additional
purportedly high-quality data, like VIXEN#super[#datetime(year: 2025, month: 10, day: 14).display()]
and NOÖSPHERE#super[#datetime(year: 2025, month: 10, day: 19).display()] fail outright, performing
badly in fixed-nodes tests and even worse in tests under time control.

= Methods <sec:methods>

== Data scale inconsistency
Hypothesis: Later data was generated with networks possessing different evaluation scale to earlier
data, preventing networks from easily learning.

Refutation#sub[1]: It seems that simply scaling some subset of the data should not affect network
performance all that much - a multiplicative factor is exactly the sort of thing you'd expect SGD to
wash right over.

Refutation#sub[2]: All datapacks in Viridithas's training set were normalised s.t. the mean absolute
evaluation within each datapack was 450cp#footnote[Except datasets generated from opening books,
  and with slight error in newer datapacks with lower TBWIN scores.], by scaling each evaluation lower
than the threshold for game-theoretic scores.

#figure(
  image("unnormalised.png"),
  caption: [Datapacks before normalisation],
)

#figure(
  image("renormalised.png"),
  caption: [Datapacks after normalisation],
)

NOÖSPHERE was trained on the resulting normalised data, and failed in the same manner as all
previous networks#footnote[#link("https://ob.expositor.dev/test/177/")].

Caveats: Mean absolute evaluation may not be the correct metric for normalisation - particularly as
newer data is generated using 25knode budgets, making it much stronger than older data, which uses
5k node budgets. Stronger evaluations generally trend toward extremes#footnote[As they are closer
  to solving the game-theoretic value of any given position.], and so the averaging procedure used for
normalisation is perhaps ill-advised, as we are operating on an assumedly bi-modal distribution that
has become sharper around its modes, perhaps unevenly.

#figure(
  image("old-data.png"),
  caption: [Distribution of absolute evaluations in an older, known-good dataset.],
)

#figure(
  image("new-data.png"),
  caption: [Distribution of absolute evaluations in the newest datasets. This one seems somewhat more bi-modal.],
)

== Network saturation

Hypothesis: It may be that the network architecture used by DELENDA, introduced by
HYPERSTITION#super[#datetime(year: 2024, month: 8, day: 9).display()], cannot be trained to a level
of quality higher than that of DELENDA.

Refutation: A network trained on a blend of high-quality data and was provided by Zuppa D.
Cipolle. This network was identical in architecture to DELENDA, with the caveat that $D_l_0 =
1536$ instead of DELENDA's $D_l_0 = 2048$. As such, this network was strictly weaker in terms
of theoretical representative capacity. At long time control, this network was significantly
stronger#footnote[#link("https://ob.expositor.dev/test/145/")] than DELENDA in actual play.

Caveats: N/A

== Evaluation scale dependence

Hypothesis: Viridithas's search heuristics are tuned around the evaluation scale of DELENDA. Newer
networks are "better quality" in some principled sense, but are worse in practice due to under- or
over-aggressive pruning.

Refutation: The evaluations of DELENDA and NOÖSPHERE were recorded across an invocation of
#raw("viridithas bench"), revealing that DELENDA's evaluation scale is approximately 0.94 that of
NOÖSPHERE's evaluation scale. A version of Viridithas was produced using NOÖSPHERE was produced
that downscaled the network outputs by this margin. This version of Viridithas failed in a manner
indistinguishable from the unscaled variant#footnote[#link("https://ob.expositor.dev/test/179/")].

Caveats: Measuring the evaluation scale of a neural network in the manner described above appears to
be very unreliable - NOÖSPHERE#sub[0.94] appeared to have an evaluation scale somewhat below that of
DELENDA, despite 0.94 being the correct ratio given original measurements. *This hypothesis may be
  worth revisiting.*

== Data corruption

Hypothesis: Newer data is corrupted in some manner, either due to bugs in data generation, bugs in
data processing, or some secret third thing.

Refutation: Two small $D_l_0=256$ networks, SOL#sub[old] and SOL#sub[new], were
trained on small samples of old and new data respectively. SOL#sub[old] was trained
on 19 GB of 5k-node DFRC data from a single November 2024 run, while SOL#sub[new]
was trained on 19 GB of 25k-node DFRC data from combined runs since May 2025. Both
networks were trained using the standard Viridithas training pipeline. When evaluated
under fixed-nodes and under time control, SOL#sub[new] significantly outperformed
SOL#sub[old]#footnote[#link("https://ob.expositor.dev/test/180/")], and exhibited positive scaling
from fixed-nodes to time control#footnote[#link("https://ob.expositor.dev/test/181/")].

Caveats: SOL networks are around $1/8$th the size of DELENDA, and so may not be representative of
the behaviour of larger networks.
