class_name SideHeads
extends RefCounted
## Picks who paints a head: the face belongs to the body, hair and hat to
## the look. A new face is one painter and one entry here.


static func paint(brush: SideBrush, s: SideSubject) -> void:
	match s.frame.body.head:
		SideBody.Head.MAN:
			SideManHead.paint(brush, s)
		SideBody.Head.GAUNT:
			SidePauperHead.paint(brush, s)
		_:
			SideHeadPainter.paint(brush, s)
