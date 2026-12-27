class_name BeastKinds
extends RefCounted
## The measures of every four-legged kind, in rig units (a grown person is
## about 100 tall, y grows down, the ground is y 0), standing and looking
## right. Kinds of one skeleton share every move. The numbers were traced from
## the approved preview; what each means is in BeastKind.
## [codeblock]
## var tiger := BeastKinds.get_kind(&"tiger")
## [/codeblock]

const KINDS: Dictionary[StringName, Dictionary] = {
	&"horse": {
		"head_id": &"horse", "is_hoofed": true, "line": 1.45, "unit": 1, "head_size": 0.8, "head_length": 40,
		"rump": Vector2(-42, -78), "chest": Vector2(36, -76), "hip": Vector2(-36, -72), "elbow": Vector2(24, -53), "shoulder": Vector2(26, -71),
		"hock_min": 8, "elbow_min": 9, "far_up": 1.6, "gap": 3, "butt": 0.5,
		"top": [Vector2(0, 5), Vector2(0.12, 12), Vector2(0.3, 12.6), Vector2(0.5, 10.6), Vector2(0.66, 13.2), Vector2(0.8, 17.5), Vector2(0.92, 17.5), Vector2(1, 12)],
		"low": [Vector2(0, 9), Vector2(0.14, 19.5), Vector2(0.32, 21.5), Vector2(0.52, 25), Vector2(0.74, 26.5), Vector2(0.92, 20), Vector2(1, 11)],
		"neck_at": Vector2(32, -76), "neck_angle": 0.62, "neck_length": 42, "neck_curve": -0.12, "neck_radii": [16.5, 11, 8], "neck_from": 0.8, "neck_to": 0.99, "head_angle": 1.04,
		"hind": {"offset": -4, "spread": 14, "bones": [21.5, 25, 21.7], "cannon": 0.1, "foot": Vector2(4.4, 9.2), "paw": 0.84, "radii": [13.7, 6, 3.7, 2.8, 2, 2.4]},
		"fore": {"offset": 5, "spread": 8, "bones": [27, 18.5], "cannon": 0, "foot": Vector2(4.4, 9.2), "paw": 0.84, "radii": [12.2, 7.1, 4.3, 2.9, 2, 2.4]},
		"tail_id": &"hair", "tail_at": Vector2(-43, -84), "tail_length": 58, "tail_width": 7.6, "tail_low": Vector2(2.35, 1.62), "tail_high": Vector2(3.35, 2.5), "tail_sway": 0.2,
		"gaits": {&"walk": Vector2(96, 66), &"trot": Vector2(150, 44), &"gallop": Vector2(270, 30)},
	},
	&"buffalo": {
		"head_id": &"ox", "is_hoofed": true, "is_cloven": true, "line": 1.45, "unit": 1, "head_size": 1, "head_length": 37,
		"rump": Vector2(-46, -70), "chest": Vector2(38, -68), "hip": Vector2(-33, -66), "elbow": Vector2(25, -44), "shoulder": Vector2(27, -62),
		"hock_min": 8, "elbow_min": 9, "far_up": 1.6, "gap": 3, "butt": 0.5,
		"top": [Vector2(0, 5), Vector2(0.1, 13), Vector2(0.3, 14), Vector2(0.55, 14), Vector2(0.8, 17), Vector2(0.95, 14), Vector2(1, 10)],
		"low": [Vector2(0, 10), Vector2(0.14, 20), Vector2(0.35, 26), Vector2(0.58, 29), Vector2(0.78, 26), Vector2(0.94, 20), Vector2(1, 12)],
		"neck_at": Vector2(30, -68), "neck_angle": 0.22, "neck_length": 34, "neck_curve": 0.1, "neck_radii": [19, 14.5, 11], "neck_from": 0.88, "neck_to": 0.99, "head_angle": 0.62,
		"hind": {"offset": -3, "spread": 11, "bones": [20.5, 24, 18.5], "cannon": 0.1, "foot": Vector2(3, 7.4), "paw": 0.98, "radii": [16, 7.2, 4.6, 3.4, 2.6, 3.1]},
		"fore": {"offset": 3.5, "spread": 7, "bones": [22, 14.4], "cannon": 0, "foot": Vector2(3, 7.4), "paw": 0.98, "radii": [13.2, 8.8, 5.6, 3.8, 2.8, 3.3]},
		"tail_id": &"tuft", "tail_at": Vector2(-48, -72), "tail_length": 46, "tail_width": 3.2, "tail_low": Vector2(2.1, 1.6), "tail_high": Vector2(3.2, 2.7), "tail_sway": 0.34,
		"gaits": {&"walk": Vector2(76, 78), &"trot": Vector2(104, 50), &"gallop": Vector2(190, 34)},
	},
	&"pig": {
		"head_id": &"pig", "is_hoofed": true, "is_cloven": true, "line": 1.25, "unit": 0.55, "head_size": 0.95, "head_length": 26,
		"rump": Vector2(-29, -31), "chest": Vector2(23, -30), "hip": Vector2(-20, -28), "elbow": Vector2(15, -17), "shoulder": Vector2(16, -27),
		"hock_min": 4, "elbow_min": 5, "far_up": 1, "gap": 3, "butt": 0.5,
		"top": [Vector2(0, 5), Vector2(0.12, 12), Vector2(0.35, 13.5), Vector2(0.55, 11.5), Vector2(0.8, 13), Vector2(1, 9)],
		"low": [Vector2(0, 7), Vector2(0.15, 14), Vector2(0.4, 18.5), Vector2(0.62, 19), Vector2(0.85, 15), Vector2(1, 9)],
		"neck_at": Vector2(18, -31), "neck_angle": 0.05, "neck_length": 15, "neck_curve": 0, "neck_radii": [14, 13.5, 11.5], "neck_from": 0.9, "neck_to": 0.98, "head_angle": 0.18,
		"hind": {"offset": -0.6, "spread": 5, "bones": [8.8, 10.2, 8.2], "cannon": 0.1, "foot": Vector2(1.4, 4.1), "paw": 0.57, "radii": [10, 5.2, 3.3, 2.2, 1.7, 2]},
		"fore": {"offset": 1.2, "spread": 3.5, "bones": [8, 5.6], "cannon": 0, "foot": Vector2(1.4, 4.1), "paw": 0.57, "radii": [8.5, 5, 3.1, 2.2, 1.8, 2]},
		"tail_id": &"curl", "tail_at": Vector2(-32, -36), "tail_length": 10, "tail_width": 2, "tail_low": Vector2(3, 3), "tail_high": Vector2(3, 3), "tail_sway": 0.2,
		"gaits": {&"walk": Vector2(32, 46), &"trot": Vector2(46, 28), &"gallop": Vector2(84, 22)},
	},
	&"tiger": {
		"head_id": &"tiger", "is_hoofed": false, "line": 1.334, "unit": 0.672, "head_size": 0.5, "head_length": 28,
		"rump": Vector2(-35.28, -48.72), "chest": Vector2(26.376, -40.992), "hip": Vector2(-26.88, -46.2), "elbow": Vector2(9.618, -28.644), "shoulder": Vector2(17.934, -40.194), "blade": Vector2(12.894, -53.13),
		"hock_min": 4.2, "elbow_min": 5.04, "far_up": 1.176, "gap": 1.008, "butt": 0.1, "sink": 2.31, "prowl": 0.2,
		"top": [Vector2(0, 4.2), Vector2(0.136, 8.232), Vector2(0.35, 8.736), Vector2(0.56, 7.056), Vector2(0.65, 6.552), Vector2(0.79, 7.392), Vector2(0.93, 8.904), Vector2(1, 9.24)],
		"low": [Vector2(0, 6.72), Vector2(0.136, 12.6), Vector2(0.35, 10.92), Vector2(0.56, 14.784), Vector2(0.65, 16.632), Vector2(0.79, 16.8), Vector2(0.93, 14.28), Vector2(1, 11.256)],
		"neck_at": Vector2(21, -42.84), "neck_angle": 0.42, "neck_length": 15.096, "neck_curve": 0.1, "neck_radii": [9.346, 6.888, 5.786], "neck_from": 0.86, "neck_to": 0.98, "head_angle": 0.26,
		"hind": {"offset": -7.623, "spread": 10.08, "bones": [18.018, 16.863, 13.167], "cannon": 0.24, "foot": Vector2(2.352, 3.276), "paw": 0.672, "radii": [9.072, 4.116, 3.78, 3.024, 2.268, 2.184]},
		"fore": {"offset": 6.93, "spread": 6.72, "bones": [17.787, 7.946], "cannon": 0, "foot": Vector2(2.016, 3.108), "paw": 0.739, "radii": [7.56, 5.712, 4.116, 2.94, 2.52, 2.52], "upper_arm": 13.86},
		"tail_id": &"round", "tail_at": Vector2(-34.44, -50.4), "tail_length": 53.76, "tail_width": 1.932, "tail_low": Vector2(2.36, 1.9), "tail_high": Vector2(3.3, 3.9), "tail_sway": 0.3, "tail_curl": 0.5,
		"gaits": {&"walk": Vector2(73.92, 80.64), &"trot": Vector2(84, 42), &"gallop": Vector2(220.08, 32)},
	},
	&"wolf": {
		"head_id": &"dog", "is_hoofed": false, "line": 1.147, "unit": 0.42, "head_size": 0.469, "head_length": 27,
		"rump": Vector2(-19.664, -28.789), "chest": Vector2(16.769, -25.761), "hip": Vector2(-14.7, -27.3), "elbow": Vector2(6.867, -16.926), "shoulder": Vector2(11.781, -23.751), "blade": Vector2(8.803, -31.395),
		"hock_min": 2.8, "elbow_min": 3.15, "far_up": 0.84, "gap": 0.84, "butt": 0.1, "sink": 0.682, "prowl": 0.2,
		"top": [Vector2(0, 2.383), Vector2(0.136, 4.67), Vector2(0.35, 4.956), Vector2(0.56, 4.003), Vector2(0.65, 3.717), Vector2(0.79, 4.193), Vector2(0.93, 5.051), Vector2(1, 5.242)],
		"low": [Vector2(0, 3.733), Vector2(0.136, 6.999), Vector2(0.35, 6.066), Vector2(0.56, 8.212), Vector2(0.65, 9.238), Vector2(0.79, 9.332), Vector2(0.93, 6.663), Vector2(1, 5.252)],
		"neck_at": Vector2(13.593, -27.052), "neck_angle": 0.72, "neck_length": 12.348, "neck_curve": 0.1, "neck_radii": [6.155, 4.768, 4.074], "neck_from": 0.84, "neck_to": 0.98, "head_angle": 0.2,
		"hind": {"offset": -4.505, "spread": 4.9, "bones": [10.647, 9.964, 7.78], "cannon": 0.2, "foot": Vector2(1.195, 1.665), "paw": 0.341, "radii": [4.61, 2.092, 1.921, 1.537, 1.153, 1.11]},
		"fore": {"offset": 4.095, "spread": 3.5, "bones": [10.511, 4.696], "cannon": 0, "foot": Vector2(1.024, 1.579), "paw": 0.376, "radii": [3.842, 2.903, 2.092, 1.494, 1.281, 1.281], "upper_arm": 8.19},
		"tail_id": &"brush", "tail_at": Vector2(-19.167, -29.782), "tail_length": 23.8, "tail_width": 3.78, "tail_low": Vector2(2.3, 1.9), "tail_high": Vector2(3.3, 3.5), "tail_sway": 0.3,
		"gaits": {&"walk": Vector2(40.95, 58.8), &"trot": Vector2(53.2, 34), &"gallop": Vector2(130.2, 26)},
	},
	&"cat": {
		"head_id": &"cat", "is_hoofed": false, "line": 0.85, "unit": 0.252, "head_size": 0.34, "head_length": 17,
		"rump": Vector2(-10.118, -14.025), "chest": Vector2(7.631, -11.801), "hip": Vector2(-7.7, -13.3), "elbow": Vector2(2.807, -8.246), "shoulder": Vector2(5.201, -11.571), "blade": Vector2(3.75, -15.295),
		"hock_min": 1.68, "elbow_min": 1.82, "far_up": 0.56, "gap": 1.26, "butt": 0.1, "sink": 0.665, "prowl": 0.2,
		"top": [Vector2(0, 1.209), Vector2(0.136, 2.37), Vector2(0.35, 2.515), Vector2(0.56, 2.031), Vector2(0.65, 1.886), Vector2(0.79, 2.128), Vector2(0.93, 2.563), Vector2(1, 2.66)],
		"low": [Vector2(0, 1.935), Vector2(0.136, 3.627), Vector2(0.35, 3.144), Vector2(0.56, 4.256), Vector2(0.65, 4.788), Vector2(0.79, 4.836), Vector2(0.93, 4.111), Vector2(1, 3.24)],
		"neck_at": Vector2(6.084, -12.333), "neck_angle": 0.75, "neck_length": 3.871, "neck_curve": 0.1, "neck_radii": [2.69, 1.983, 1.666], "neck_from": 0.84, "neck_to": 0.98, "head_angle": 0.22,
		"hind": {"offset": -2.195, "spread": 2.8, "bones": [5.187, 4.854, 3.79], "cannon": 0.24, "foot": Vector2(0.677, 0.943), "paw": 0.193, "radii": [2.612, 1.185, 1.088, 0.871, 0.653, 0.629]},
		"fore": {"offset": 1.995, "spread": 1.82, "bones": [5.12, 2.288], "cannon": 0, "foot": Vector2(0.58, 0.895), "paw": 0.213, "radii": [2.176, 1.644, 1.185, 0.846, 0.725, 0.725], "upper_arm": 3.99},
		"tail_id": &"round", "tail_at": Vector2(-9.876, -14.509), "tail_length": 15.476, "tail_width": 0.556, "tail_low": Vector2(2.36, 1.9), "tail_high": Vector2(4.3, 5), "tail_sway": 0.3, "tail_curl": 0.5, "tail_end": 0.9,
		"gaits": {&"walk": Vector2(21.28, 53.76), &"trot": Vector2(26.6, 30), &"gallop": Vector2(65.8, 24)},
	},
	&"cow": {
		"head_id": &"ox", "is_hoofed": true, "is_cloven": true, "has_dewlap": true, "line": 1.45, "unit": 1, "head_size": 0.92, "head_length": 37,
		"rump": Vector2(-42, -73), "chest": Vector2(35, -72), "hip": Vector2(-30, -69), "elbow": Vector2(23, -49), "shoulder": Vector2(25, -66),
		"hock_min": 8, "elbow_min": 9, "far_up": 1.6, "gap": 3, "butt": 0.5,
		"top": [Vector2(0, 5), Vector2(0.1, 12), Vector2(0.3, 12), Vector2(0.55, 11), Vector2(0.76, 15), Vector2(0.86, 21), Vector2(0.95, 14), Vector2(1, 9)],
		"low": [Vector2(0, 9), Vector2(0.14, 17), Vector2(0.35, 21), Vector2(0.58, 24), Vector2(0.78, 23), Vector2(0.94, 18), Vector2(1, 11)],
		"neck_at": Vector2(30, -68), "neck_angle": 0.5, "neck_length": 32, "neck_curve": 0.1, "neck_radii": [16, 11.5, 9], "neck_from": 0.88, "neck_to": 0.99, "head_angle": 0.6,
		"hind": {"offset": -3, "spread": 11, "bones": [21.4, 25, 20], "cannon": 0.1, "foot": Vector2(3, 7.4), "paw": 0.89, "radii": [13.7, 6, 3.9, 2.9, 2.2, 2.7]},
		"fore": {"offset": 3.5, "spread": 7, "bones": [25, 16.4], "cannon": 0, "foot": Vector2(3, 7.4), "paw": 0.89, "radii": [11.3, 7.6, 4.7, 3.1, 2.3, 2.8]},
		"tail_id": &"tuft", "tail_at": Vector2(-44, -76), "tail_length": 46, "tail_width": 3.2, "tail_low": Vector2(2.1, 1.6), "tail_high": Vector2(3.2, 2.7), "tail_sway": 0.34,
		"gaits": {&"walk": Vector2(76, 78), &"trot": Vector2(104, 50), &"gallop": Vector2(190, 34)},
	},
	&"dog": {
		"head_id": &"dog", "is_hoofed": false, "line": 1.147, "unit": 0.42, "head_size": 0.425, "head_length": 27,
		"rump": Vector2(-19.664, -28.789), "chest": Vector2(16.769, -25.761), "hip": Vector2(-14.7, -27.3), "elbow": Vector2(6.867, -16.926), "shoulder": Vector2(11.781, -23.751), "blade": Vector2(8.803, -31.395),
		"hock_min": 2.8, "elbow_min": 3.15, "far_up": 0.84, "gap": 0.84, "butt": 0.1, "sink": 0.682, "prowl": 0.2,
		"top": [Vector2(0, 2.383), Vector2(0.136, 4.67), Vector2(0.35, 4.956), Vector2(0.56, 4.003), Vector2(0.65, 3.717), Vector2(0.79, 4.193), Vector2(0.93, 5.051), Vector2(1, 5.242)],
		"low": [Vector2(0, 3.733), Vector2(0.136, 6.999), Vector2(0.35, 6.066), Vector2(0.56, 8.212), Vector2(0.65, 9.238), Vector2(0.79, 9.332), Vector2(0.93, 6.663), Vector2(1, 5.252)],
		"neck_at": Vector2(13.593, -27.052), "neck_angle": 0.85, "neck_length": 11.731, "neck_curve": 0.1, "neck_radii": [5.171, 3.728, 3.294], "neck_from": 0.84, "neck_to": 0.98, "head_angle": 0.2,
		"hind": {"offset": -4.505, "spread": 4.9, "bones": [10.647, 9.964, 7.78], "cannon": 0.2, "foot": Vector2(1.195, 1.665), "paw": 0.341, "radii": [4.61, 2.092, 1.921, 1.537, 1.153, 1.11]},
		"fore": {"offset": 4.095, "spread": 3.5, "bones": [10.511, 4.696], "cannon": 0, "foot": Vector2(1.024, 1.579), "paw": 0.376, "radii": [3.842, 2.903, 2.092, 1.494, 1.281, 1.281], "upper_arm": 8.19},
		"tail_id": &"brush", "tail_at": Vector2(-19.167, -29.782), "tail_length": 21, "tail_width": 2.73, "tail_low": Vector2(2.7, 2.6), "tail_high": Vector2(4, 5.2), "tail_sway": 0.3, "tail_curl": 1,
		"gaits": {&"walk": Vector2(40.95, 58.8), &"trot": Vector2(53.2, 34), &"gallop": Vector2(130.2, 26)},
	},
	&"fox": {
		"head_id": &"dog", "is_hoofed": false, "line": 1.147, "unit": 0.35, "head_size": 0.425, "head_length": 27,
		"rump": Vector2(-17.309, -23.253), "chest": Vector2(12.118, -20.807), "hip": Vector2(-13.3, -22.05), "elbow": Vector2(4.12, -13.671), "shoulder": Vector2(8.088, -19.183), "blade": Vector2(5.683, -25.357),
		"hock_min": 2.8, "elbow_min": 3.15, "far_up": 0.84, "gap": 0.84, "butt": 0.1, "sink": 0.551, "prowl": 0.2,
		"top": [Vector2(0, 1.924), Vector2(0.136, 3.772), Vector2(0.35, 4.003), Vector2(0.56, 3.233), Vector2(0.65, 3.002), Vector2(0.79, 3.387), Vector2(0.93, 4.08), Vector2(1, 4.234)],
		"low": [Vector2(0, 3.015), Vector2(0.136, 5.653), Vector2(0.35, 4.899), Vector2(0.56, 6.633), Vector2(0.65, 7.462), Vector2(0.79, 7.537), Vector2(0.93, 5.381), Vector2(1, 4.242)],
		"neck_at": Vector2(9.552, -21.85), "neck_angle": 0.75, "neck_length": 10.187, "neck_curve": 0.1, "neck_radii": [4.924, 3.728, 3.294], "neck_from": 0.84, "neck_to": 0.98, "head_angle": 0.2,
		"hind": {"offset": -3.638, "spread": 4.9, "bones": [8.599, 8.048, 6.284], "cannon": 0.2, "foot": Vector2(0.965, 1.345), "paw": 0.276, "radii": [3.724, 1.689, 1.552, 1.241, 0.931, 0.896]},
		"fore": {"offset": 3.307, "spread": 3.5, "bones": [8.489, 3.793], "cannon": 0, "foot": Vector2(0.827, 1.276), "paw": 0.303, "radii": [3.103, 2.345, 1.689, 1.207, 1.034, 1.034], "upper_arm": 6.615},
		"tail_id": &"brush", "tail_at": Vector2(-16.908, -24.055), "tail_length": 28, "tail_width": 4.9, "tail_low": Vector2(2.6, 2.5), "tail_high": Vector2(3.5, 3.9), "tail_sway": 0.26,
		"gaits": {&"walk": Vector2(33.075, 54.6), &"trot": Vector2(43.4, 32), &"gallop": Vector2(109.2, 26)},
	},
	&"nine_tails": {
		"head_id": &"dog", "is_hoofed": false, "line": 1.147, "unit": 0.35, "head_size": 0.425, "head_length": 27,
		"rump": Vector2(-17.309, -23.253), "chest": Vector2(12.118, -20.807), "hip": Vector2(-13.3, -22.05), "elbow": Vector2(4.12, -13.671), "shoulder": Vector2(8.088, -19.183), "blade": Vector2(5.683, -25.357),
		"hock_min": 2.8, "elbow_min": 3.15, "far_up": 0.84, "gap": 0.84, "butt": 0.1, "sink": 0.551, "prowl": 0.2,
		"top": [Vector2(0, 1.924), Vector2(0.136, 3.772), Vector2(0.35, 4.003), Vector2(0.56, 3.233), Vector2(0.65, 3.002), Vector2(0.79, 3.387), Vector2(0.93, 4.08), Vector2(1, 4.234)],
		"low": [Vector2(0, 3.015), Vector2(0.136, 5.653), Vector2(0.35, 4.899), Vector2(0.56, 6.633), Vector2(0.65, 7.462), Vector2(0.79, 7.537), Vector2(0.93, 5.381), Vector2(1, 4.242)],
		"neck_at": Vector2(9.552, -21.85), "neck_angle": 0.75, "neck_length": 10.187, "neck_curve": 0.1, "neck_radii": [4.924, 3.728, 3.294], "neck_from": 0.84, "neck_to": 0.98, "head_angle": 0.2,
		"hind": {"offset": -3.638, "spread": 4.9, "bones": [8.599, 8.048, 6.284], "cannon": 0.2, "foot": Vector2(0.965, 1.345), "paw": 0.276, "radii": [3.724, 1.689, 1.552, 1.241, 0.931, 0.896]},
		"fore": {"offset": 3.307, "spread": 3.5, "bones": [8.489, 3.793], "cannon": 0, "foot": Vector2(0.827, 1.276), "paw": 0.303, "radii": [3.103, 2.345, 1.689, 1.207, 1.034, 1.034], "upper_arm": 6.615},
		"tail_id": &"nine", "tail_at": Vector2(-17.5, -23.8), "tail_length": 43.4, "tail_width": 4.48, "tail_low": Vector2(3.55, 3.55), "tail_high": Vector2(4.15, 4.25), "tail_sway": 0.2,
		"gaits": {&"walk": Vector2(33.075, 54.6), &"trot": Vector2(43.4, 32), &"gallop": Vector2(109.2, 26)},
	},
}

static var _kinds: Dictionary[StringName, BeastKind] = {}


static func get_kind(kind_id: StringName) -> BeastKind:
	if not _kinds.has(kind_id):
		assert(KINDS.has(kind_id), "BeastKinds: there is no kind %s" % kind_id)
		_kinds[kind_id] = BeastKind.new(KINDS[kind_id])
	return _kinds[kind_id]
