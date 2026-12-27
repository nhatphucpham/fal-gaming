class_name SideHatLines
extends RefCounted
## The outlines of the hats of SideHat, in the head's own space: crown -23.8,
## brow -14.4, eye -11.2. Those from the side are bent for the half-turned
## head, except brims wider than a head.

## Outline, fold, shine and shade from the side, then turned.
const CLOTH: Dictionary[SideLook.Hat, Array] = {
	SideLook.Hat.CAP: [
		"M9.7-17Q-.53-21.4-12.96-14.4Q-14.61-19.6-14.39-26Q-11.97-29-4.27-29.2Q4.53-29.4 8.49-26.8Q10.25-22 9.7-17Z", "M9.59-21Q-.97-25.4-13.73-18.8",
		"M1.23-27.2Q5.19-27 6.73-25.4", "M-15.27-10.6L-15.27-32.6L-6.91-32.6Q-9.77-24.6-8.01-14.6Z",
		"M-10.15-15.8Q0-20.2 10.15-15.8Q10.9-21.6 9.21-26.8Q0-30.6-9.21-26.8Q-10.9-21.6-10.15-15.8Z", "M-10.34-20Q0-24.4 10.34-20",
		"M2.82-27.6Q6.02-27.2 7.33-25.8", "M-11.28-13L-11.28-33L-5.26-33Q-7.52-24-6.2-15Z"],
	SideLook.Hat.TURBAN: [
		"M10.25-16Q-.31-20-12.41-12.4Q-14.61-16-13.51-19.2Q-3.17-27 9.37-22.6Q11.57-19.4 10.25-16Z", "M10.69-18.6Q-.97-23.2-13.51-15.2M10.25-20.8Q-.97-25.2-13.51-17.6",
		"M3.43-22.6Q6.73-22.2 8.49-21.2", "M-15.27-8.6L-15.27-24.6L-7.57-24.6Q-9.77-18.6-8.23-12.6Z",
		"M-10.15-15.2Q0-19.8 10.15-15.2Q11.66-18.4 10.15-21.2Q0-26.4-10.15-21.2Q-11.66-18.4-10.15-15.2Z", "M-10.72-17.2Q-3.76-20.2 1.88-21.6M10.72-17.2Q3.76-20.2-1.88-21.6M-10.34-19.4Q-4.7-21.8-.94-23.2M10.34-19.4Q4.7-21.8 .94-23.2",
		"M3.76-23.4Q6.58-22.8 8.08-21.8", "M-12.22-11L-12.22-25L-6.02-25Q-7.9-19-6.58-14Z"],
}
## Straw: outline, ribs and rings, from the side, the front and behind.
const CONE_SIDE: Array[String] = ["M-1.4-36.4Q8.4-26.4 19-16.4Q-.6-12.2-21.6-13Q-11.6-25.6-1.4-36.4Z", "M-1.4-36.4Q-9-24-12-13.2M-1.4-36.4Q-2.4-24-1.4-13.4M-1.4-36.4Q5-26 9-15", "M-8.2-28.6Q-1.4-27 6-29.2M-14.8-20.8Q-1.2-18.4 12.4-22.4"]
const CONE_FRONT: Array[String] = ["M0-36.8Q10.4-26.4 20.6-14.8Q0-11.4-20.6-14.8Q-10.4-26.4 0-36.8Z", "M0-36.8Q-7-24-10-13.6M0-36.8L0-13.2M0-36.8Q7-24 10-13.6", "M-6.8-29.4Q0-27.6 6.8-29.4M-13.6-22Q0-19.2 13.6-22"]
const STRAP_SIDE := "M-3.6-13.4Q.4-3 5.4-.5"
const STRAP_FRONT := "M-9.4-13Q-7.4-3.4-1.4-.7M9.4-13Q7.4-3.4 1.4-.7"
## Iron: dome, its light, its border and what guards cheeks and nape.
const DOME: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M10.8-16.8Q11-27.8-1.4-29Q-14.8-28.6-15.2-15.2Q-2-14 10.8-16.8Z", SideHead.View.FRONT: "M-11.4-15.8Q-12-28.4 0-29.2Q12-28.4 11.4-15.8Q0-18.4-11.4-15.8Z",
	SideHead.View.BACK: "M-11.6-14.4Q-12.2-28.4 0-29.2Q12.2-28.4 11.6-14.4Q0-12-11.6-14.4Z",
}
const DOME_LIGHTS: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M1.6-26.2Q6.8-24.8 7.8-20.4", SideHead.View.FRONT: "M3-26.4Q7.6-24.8 8.4-20.2", SideHead.View.BACK: "M3-26.2Q7.6-24.6 8.6-19.6",
}
const DOME_SHADES: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M-17-32L-6-32Q-12-24-9.4-12L-17-12Z", SideHead.View.FRONT: "M-14-32L-4.4-32Q-9.4-24-7.6-12L-14-12Z", SideHead.View.BACK: "M-14-32L-4.4-32Q-9.4-24-7.6-10L-14-10Z",
}
const BORDERS: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M11.4-15Q11.8-17.4 11-19Q-1.4-16.6-15.2-18Q-16.2-15.4-15.4-13Q-1.4-12 11.4-15Z", SideHead.View.FRONT: "M-12-14Q-12.6-17-11.8-18.8Q0-21.4 11.8-18.8Q12.6-17 12-14Q0-16.8-12-14Z",
	SideHead.View.BACK: "M-12.2-12.6Q-12.8-15.4-12-17.6Q0-15 12-17.6Q12.8-15.4 12.2-12.6Q0-9.8-12.2-12.6Z",
}
const NAPE_GUARDS: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M1.6-14.2Q3.6-9.4 1.6-3.8Q-.6-1.6-3-2.6L-6 2.4Q-12 3.4-17.4-.4Q-15.8-7-15.2-14Z", SideHead.View.BACK: "M-12.4-13.4Q-13-5-14.4.6Q0 5.6 14.4.6Q13-5 12.4-13.4Q0-10.6-12.4-13.4Z",
}
const CHEEK_GUARDS_FRONT := "M-12-14.6Q-13.4-6-10.4 0Q-7-1.4-6.4-4.4Q-8.6-9-8.4-14.4ZM12-14.6Q13.4-6 10.4 0Q7-1.4 6.4-4.4Q8.6-9 8.4-14.4Z"
const GUARD_ROWS: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M-15.8-9.4Q-7-7.6 2.6-9.6M-16.6-5Q-8-2.6 2-5M-17-.8Q-11 1.2-4-.6", SideHead.View.BACK: "M-13-8.6Q0-5.4 13-8.6M-13.8-3.8Q0-.4 13.8-3.8",
}
const PLUME_SIDE := "M-1-29Q-2.4-36.4-9-39.4Q-16.6-41.4-22-34.4Q-17-36.4-13.8-34.2Q-7.4-32.6-3.4-28.4Z"
const PLUME_FRONT := "M-1.2-29Q-4.6-34-3-39.6Q0-43.6 3-39.6Q4.6-34 1.2-29Z"
## A cloth hood down to the shoulders, and its folds.
const HOOD: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M11-16.2Q11.2-26.8-.4-28Q-10.6-28.4-17.4-23.4Q-15.2-17.6-15-9.6Q-14.8-1.8-15.4 4.4Q-7 8 3.2 5.2Q1.2-.4.6-7Q.8-12.6 5-15.6Q7.8-17.2 11-16.2Z",
	SideHead.View.FRONT: "M0-29Q-12.6-28-13-13.6Q-13-4-14.6 4Q-7 7.4-4 3.4Q-8.8-3.4-9.2-10.4Q-7-17 0-19Q7-17 9.2-10.4Q8.8-3.4 4 3.4Q7 7.4 14.6 4Q13-4 13-13.6Q12.6-28 0-29Z",
	SideHead.View.BACK: "M0-29Q-12.6-28-13-13.6Q-13-4-14.6 4Q0 9.6 14.6 4Q13-4 13-13.6Q12.6-28 0-29Z",
}
const HOOD_FOLDS: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M9.4-19.8Q2.4-20.8-1.8-15.2Q-4.6-9.6-2.6 3M1.4-25.6Q-8.6-23.6-10.8-9Q-11.4-2-10.8 4", SideHead.View.FRONT: "M-4.6-26Q-11-21-11.2-9Q-11.4-3-10.4 3M4.6-26Q11-21 11.2-9Q11.4-3 10.4 3",
	SideHead.View.BACK: "M0-27Q-1-14 0 4M-5.6-25Q-10-18-9.4 3M5.6-25Q10-18 9.4 3",
}
## A wide brim and a tall soft top that has bent over.
const BRIM_SIDE := "M-20.6-13Q-19-17.8-10-18.4L10-20Q17.4-20.4 19.6-17.2Q12-14.4-1-13.4Q-13-12.2-20.6-13Z"
const BRIM_FRONT := "M-20.8-14.8Q-15-19.4 0-19.6Q15-19.4 20.8-14.8Q12-13 0-13.6Q-12-13-20.8-14.8Z"
const POINT_SIDE := "M10.2-19Q6.6-28.6 .4-37Q-4.8-43-13-41.6Q-17.6-40-18.6-34.6Q-14.4-37.4-10.6-35Q-10.4-27-12.4-17.2Q-1-15.6 10.2-19Z"
const POINT_FRONT := "M-11-17.8Q-8.6-29-3-37.6Q1.4-43.6 8.4-41.4Q11.4-39.4 11.2-35.6Q7.6-37.4 6-34.4Q8.6-27 11-17.8Q0-15.4-11-17.8Z"
const HATBAND_SIDE := "M10.4-18.6L9.4-22Q-1-19-11.8-20.8L-12.6-16.8Q-1-15 10.4-18.6Z"
const HATBAND_FRONT := "M-11.2-17.2L-10.2-21.2Q0-18.6 10.2-21.2L11.2-17.2Q0-14.8-11.2-17.2Z"
const CROWN_SIDE := "M10.6-17.4L12.4-27L7-22.6L3.8-30L-1.4-23L-6.6-29.4L-9-22L-14.6-25.6L-13.6-14.8Q-1.6-14.4 10.6-17.4Z"
const CROWN_FRONT := "M-10.8-16L-12.4-26.4L-6.8-22L-4.6-28.6L0-32L4.6-28.6L6.8-22L12.4-26.4L10.8-16Q0-18.8-10.8-16Z"
const CROWN_BACK := "M-11-14.4L-12.4-25L-6.8-20.6L-4.2-27.4L0-22L4.2-27.4L6.8-20.6L12.4-25L11-14.4Q0-12-11-14.4Z"
## Two pheasant's feathers: shafts, wide in the middle and pale at the tip.
const FEATHERS_SIDE: Array[String] = ["M-3-27Q-8-44-22-47Q-32-48-37-39", "M-6-26.6Q-13-39-25-39.6Q-34-39.4-37.6-31"]
const FEATHERS_FRONT: Array[String] = ["M-5-27Q-8-42-18-46Q-26-48-30-40", "M5-27Q8-42 18-46Q26-48 30-40"]
