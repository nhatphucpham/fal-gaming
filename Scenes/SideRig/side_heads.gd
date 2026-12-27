class_name SideHeads
extends RefCounted
## Picks who paints a head: the face belongs to the body, hair and hat to
## the look. A new face is one painter and one entry here.


static func paint(brush: SideBrush, s: SideSubject) -> void:
	match s.frame.body.head:
		SideBody.Head.MAN:
			SideManHead.paint(brush, s)
		SideBody.Head.SCHOLAR:
			SideScholarHead.paint(brush, s)
		SideBody.Head.CHILD:
			SideChildHead.paint(brush, s)
		SideBody.Head.STOUT:
			SideStoutHead.paint(brush, s)
		SideBody.Head.GAUNT:
			SidePauperHead.paint(brush, s)
		SideBody.Head.OLD_MAN, SideBody.Head.OLD_WOMAN:
			SideElderHead.paint(brush, s)
		_:
			SideHeadPainter.paint(brush, s)


## Hair falling behind the body, for outfits that go with any head.
static func paint_loose_hair(brush: SideBrush, s: SideSubject) -> void:
	match s.frame.body.head:
		SideBody.Head.SCHOLAR:
			SideScholarHead.paint_loose_hair(brush, s)
		SideBody.Head.MAN:
			SideClothPainter.paint_headband(brush, s)
		SideBody.Head.GAUNT:
			SideClothPainter.paint_hair(brush, s)
			SideClothPainter.paint_headband(brush, s)
		_:
			if not s.is_hair_up:
				SideClothPainter.paint_hair(brush, s)
