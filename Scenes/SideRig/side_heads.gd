class_name SideHeads
extends RefCounted
## Picks who paints a head: the face belongs to the body, hair and hat to
## the look. A new face is one SideHead and one entry here.


static var _heads: Dictionary[SideBody.Head, GDScript] = {
	SideBody.Head.WOMAN: SideWomanHead, SideBody.Head.MAN: SideManHead, SideBody.Head.SCHOLAR: SideScholarHead, SideBody.Head.CHILD: SideChildHead,
	SideBody.Head.STOUT: SideStoutHead, SideBody.Head.GAUNT: SidePauperHead, SideBody.Head.OLD_MAN: SideElderHead, SideBody.Head.OLD_WOMAN: SideElderHead,
}


static func make(brush: SideBrush, s: SideSubject) -> SideHead:
	return _heads[s.frame.body.head].new(brush, s)


static func paint(brush: SideBrush, s: SideSubject) -> void:
	make(brush, s).paint()


## Hair behind the neck, seen from the front: before the body.
static func paint_nape(brush: SideBrush, s: SideSubject) -> void:
	if s.is_front:
		make(brush, s).paint_nape()


## Hair falling behind the body, for outfits that go with any head.
static func paint_loose_hair(brush: SideBrush, s: SideSubject) -> void:
	match s.frame.body.head:
		SideBody.Head.SCHOLAR:
			SideScholarHair.paint(brush, s)
		SideBody.Head.MAN:
			SideClothPainter.paint_headband(brush, s)
		SideBody.Head.GAUNT:
			SideClothPainter.paint_hair(brush, s)
			SideClothPainter.paint_headband(brush, s)
		_:
			if not s.is_hair_up or s.has_low_tail:
				SideClothPainter.paint_hair(brush, s)


static func paint_neck(brush: SideBrush, s: SideSubject) -> SideNeck:
	var neck := make_neck(brush, s)
	neck.paint(brush, s)
	return neck


static func make_neck(brush: SideBrush, s: SideSubject) -> SideNeck:
	return SideNeck.new(s, make(brush, s).cut.is_bald)
