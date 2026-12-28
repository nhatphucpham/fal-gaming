class_name CreatureMoves
extends RefCounted
## The names of what animals can do. Kept apart from the poses, so the stage
## can speak of a move without loading every animal's body.
## [codeblock]
## figure.play(CreatureMoves.CALL)
## [/codeblock]

const STAND: StringName = &"beast.stand"
## Birds peck.
const GRAZE: StringName = &"beast.graze"
const CALL: StringName = &"beast.call"
const REAR: StringName = &"beast.rear"
const CHARGE: StringName = &"beast.charge"
const LIE: StringName = &"beast.lie"
const SIT: StringName = &"beast.sit"
const POUNCE: StringName = &"beast.pounce"
const SWIPE: StringName = &"beast.swipe"
const FLAP: StringName = &"beast.flap"
## A flinch, and lying hurt until something makes it rise.
const HIT: StringName = &"beast.hit"
const FALL: StringName = &"beast.fall"
## Low clips that last until the next one, which is gone into slowly.
const LASTING: Array[StringName] = [LIE, SIT, FALL]

const WALK: StringName = &"walk"
const TROT: StringName = &"trot"
const GALLOP: StringName = &"gallop"
const CREEP: StringName = &"creep"
const RUN: StringName = &"run"
const FLY: StringName = &"fly"
const SWIM: StringName = &"swim"
