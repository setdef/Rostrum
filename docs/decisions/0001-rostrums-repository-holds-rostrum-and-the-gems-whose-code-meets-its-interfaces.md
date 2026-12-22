---
status: accepted
date: 2026-12-21
deciders: The maintainer, who decided that rostrum, its three cameras, and its projector share one repository, and that Galley, DopeSheet, and Foley are separate projects.
---

<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Rostrum's repository holds rostrum and the gems whose code meets its interfaces

## Context and Problem Statement

rostrum describes a film's pictures as plain values and has a camera draw them, and its signatures declare the interfaces that the gems around it meet: `_Camera`, which shoots pictures into frames; `_Ruler`, which measures type; `_Painter` and `_Layer`, which a camera draws pictures and effects with; `_Scene`, a film's picture at a time; and `_Score`, a film's sound. Three cameras, rostrum-asobi, rostrum-core_graphics, and rostrum-lota, depend on rostrum when they run, and each has code that meets `_Camera`, `_Ruler`, and `_Painter`; rostrum-core_graphics and rostrum-lota also meet `_Layer`. rostrum-projector depends on rostrum and rostrum-asobi when it runs, takes a camera as `_Camera & _Ruler` and a score as `_Score`, and loads rostrum-core_graphics when its command is asked for that camera by name.

Galley, DopeSheet, and Foley don't list or require any of the five, and none of the five lists or requires them. Galley's `Type.new` takes the keywords of `Rostrum::Metrics#to_h`, DopeSheet's parts answer `at(time)`, the method of a `_Scene`, with the values a scene's picture takes, and a `Foley::Wave` answers `encoded` as a `_Score` does. Their code doesn't mention a type of rostrum's, and rostrum mentions theirs only in its doc comments.

Which gems share a repository with rostrum?

## Decision Drivers

* A change to an interface that rostrum declares changes what every gem whose code meets it has to answer, so those gems change in the same step as rostrum.
* Every commit passes the gate first. The gate type-checks each gem's code against the signatures of the repository's gems that its manifest lists, as they stand in the commit ([Steepfile](../../Steepfile)), and runs each gem's tests in a bundle that takes every gem under `gems/` from the same commit ([Gemfile](../../Gemfile)).
* The gate runs every package's tests and checks for every commit, and is kept to about a minute ([tasks/gate.rake](../../tasks/gate.rake)).
* No version of the five gems has been released, and Galley, DopeSheet, and Foley aren't on RubyGems.org, so a gem in another repository reaches the bundle only at a commit of that repository on GitHub.

## Considered Options

1. Rostrum's repository holds rostrum and the gems whose code meets its interfaces: its three cameras and rostrum-projector.
2. One repository holds these five gems and the gems for type, layout, motion, and sound, Galley, DopeSheet, and Foley among them.
3. Every gem lives in a repository of its own, rostrum and each camera included.
4. One repository holds rostrum and rostrum-projector, and each camera lives in a repository of its own.

## Decision Outcome

Chosen: option 1, because the cameras and the projector exist to serve rostrum, depend on it, and meet the interfaces it declares, so they change when one of those interfaces changes. In one repository, the gate checks an interface and every gem that meets it in one commit, and checks none of the gems that a change to the five doesn't reach.

Option 2 lost because under it the gate runs the other gems' tests and checks for every commit, though no change to the five gems changes them. Options 3 and 4 lost because under them an interface and the code that meets it live in different repositories, and no gate checks a change to both in one commit.

How the bundle and the gate take each gem is in the comments of the [Gemfile](../../Gemfile), the [Steepfile](../../Steepfile), and [tasks/seams/Steepfile](../../tasks/seams/Steepfile).

Confidence: the gate's Steep targets and tests check every camera and rostrum-projector against rostrum's signatures and code in the same commit, which a change to an interface that broke a camera would fail. No recorded comparison shows this arrangement to be better than the others; the choice rests on which drivers each option misses. Nobody has measured how much shorter the gate is without the other gems.

### Consequences

* Good, because a commit that changes `_Camera`, `_Ruler`, `_Painter`, `_Layer`, `_Scene`, or `_Score` can't pass the gate while a camera or rostrum-projector no longer meets it, so the interface and the code that meets it change together.
* Good, because the gate doesn't check the code of Galley, DopeSheet, or Foley, which no change to the five gems changes.
* Bad, because the seams between rostrum and Galley, DopeSheet, and Foley are checked from one side at most. The gate checks that `Metrics#to_h` answers what Galley's `Type.new` takes, reading Galley's signatures at the commit that `Gemfile.lock` locks (`rake seams`). Nothing checks that DopeSheet's parts still answer `at(time)`, or that a `Foley::Wave` still answers as a `_Score`.
* Bad, because a change that spans rostrum and Galley, DopeSheet, or Foley takes a commit in each repository, and the gate sees the other repository's change only when `Gemfile.lock` moves to its commit.
* Bad, because the repository releases five gems, each with its changelog, its tag prefix, and its version files, where a repository of one gem has one of each, so whoever maintains the releases looks after five of each.
* Neutral, because a camera written anywhere can still shoot a film made with rostrum, and rostrum-projector still takes one by name (`cameras:`): a camera in this repository and one outside it meet the same interfaces.

### Confirmation

[tasks/test/gemfile_test.rb](../../tasks/test/gemfile_test.rb) fails when a gem of the repository lists Galley, DopeSheet, or Foley as a dependency when it runs, or when the Gemfile takes one outside the checks group. [tasks/test/seams_test.rb](../../tasks/test/seams_test.rb) fails when rostrum lists Galley. Nothing automated checks that a gem added under `gems/` meets one of rostrum's interfaces, or that a gem in the repository still does; only review would catch either.

## More Information

Revisit the decision when the code of a gem in this repository stops mentioning rostrum's types, or the code of a gem outside it starts mentioning them; or when rostrum is on RubyGems.org, so that a camera in another repository can be checked against a released version of its interfaces.
