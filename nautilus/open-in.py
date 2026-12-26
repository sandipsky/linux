# "Open in Code" and "Open in Terminal" in Nautilus' right-click menu.
# Installed by hyprland.sh.
import shutil

from gi.repository import GLib, GObject, Nautilus


def launch(argv):
    # Without DO_NOT_REAP_CHILD, GLib double-forks: the app is detached from
    # Nautilus and leaves no zombie behind.
    GLib.spawn_async(argv, flags=GLib.SpawnFlags.SEARCH_PATH)


class OpenInExtension(GObject.GObject, Nautilus.MenuProvider):
    def _items(self, kind, paths, folder):
        # Nautilus keys menu actions by item name, and builds the selection
        # and the background menu together: with the same names in both, a
        # click on a selected folder ran the background's action (the parent
        # folder). So the names carry the menu they belong to.
        items = []
        if shutil.which("code"):
            item = Nautilus.MenuItem(name=f"OpenIn::{kind}Code", label="Open in Code")
            item.connect("activate", lambda *_: launch(["code", *paths]))
            items.append(item)
        if folder and shutil.which("alacritty"):
            item = Nautilus.MenuItem(name=f"OpenIn::{kind}Terminal", label="Open in Terminal")
            item.connect("activate", lambda *_: launch(["alacritty", "--working-directory", folder]))
            items.append(item)
        return items

    def get_file_items(self, files):
        # get_path() is None for places with no local path (trash://, recent://).
        paths = [f.get_location().get_path() for f in files]
        if not paths or None in paths:
            return []
        folder = paths[0] if len(files) == 1 and files[0].is_directory() else None
        return self._items("Selection", paths, folder)

    def get_background_items(self, current_folder):
        path = current_folder.get_location().get_path()
        return self._items("Background", [path], path) if path else []
