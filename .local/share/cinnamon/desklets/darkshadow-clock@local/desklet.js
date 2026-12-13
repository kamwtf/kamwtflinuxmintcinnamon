// DarkShadow stacked clock: hours over minutes, minutes dimmer.
// One label with two lines (no negative margins, so nothing gets clipped). Wakes once a minute.
const Desklet = imports.ui.desklet;
const St = imports.gi.St;
const GLib = imports.gi.GLib;
const Mainloop = imports.mainloop;

class DarkShadowClock extends Desklet.Desklet {
    constructor(metadata, deskletId) {
        super(metadata, deskletId);
        this.setHeader("");
        this._label = new St.Label({
            style: "font-family: Google Sans Flex; font-weight: 900; font-size: 96px; color: #ededed;"
        });
        this.setContent(this._label);
        this._timer = 0;
        this._tick();
    }

    _tick() {
        const now = GLib.DateTime.new_now_local();
        this._label.clutter_text.set_markup(
            now.format("%H") + "\n<span foreground=\"#8c8c8c\">" + now.format("%M") + "</span>");
        this._timer = Mainloop.timeout_add_seconds(60 - now.get_second(), () => {
            this._timer = 0;
            this._tick();
            return false;
        });
    }

    on_desklet_removed() {
        if (this._timer) Mainloop.source_remove(this._timer);
    }
}

function main(metadata, deskletId) {
    return new DarkShadowClock(metadata, deskletId);
}
