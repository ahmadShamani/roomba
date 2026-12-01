export type HUD = {
	open: boolean,
	reduced: boolean,
	watch: Player?,
	click: (() -> ())?,
	count: (() -> ())?,
	message: (string, number) -> (),
}
return {}
