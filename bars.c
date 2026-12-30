/* Paints the bars beside a game's picture black, once.
 *
 *   bars WINDOW WIDTH HEIGHT      (the shape of the picture, e.g. 4 3)
 *
 * The game switches to a small screen, and Wine enlarges its picture to the real one. White
 * pieces of the window from before that stay in the bars, because nobody paints there. */
#include <X11/Xlib.h>
#include <stdlib.h>

static int ignore(Display *display, XErrorEvent *error) { (void)display; (void)error; return 0; }

int main(int argc, char **argv) {
  if (argc != 4) return 2;
  Window window = strtoul(argv[1], NULL, 0);
  long shape_x = atol(argv[2]), shape_y = atol(argv[3]);
  Display *display = XOpenDisplay(NULL);
  if (!display || shape_x < 1 || shape_y < 1) return 1;
  XSetErrorHandler(ignore); /* the window can be gone at any time */
  XWindowAttributes a, screen;
  if (!XGetWindowAttributes(display, window, &a) || !XGetWindowAttributes(display, a.root, &screen)) return 1;
  if (a.width < screen.width || a.height < screen.height) return 1; /* not enlarged yet */
  XGCValues values = {.foreground = BlackPixel(display, DefaultScreen(display)), .subwindow_mode = ClipByChildren};
  GC gc = XCreateGC(display, window, GCForeground | GCSubwindowMode, &values);
  int x = (int)((a.width - a.height * shape_x / shape_y) / 2), y = (int)((a.height - a.width * shape_y / shape_x) / 2);
  if (x > 0) {
    XFillRectangle(display, window, gc, 0, 0, x, a.height);
    XFillRectangle(display, window, gc, a.width - x, 0, x, a.height);
  }
  if (y > 0) {
    XFillRectangle(display, window, gc, 0, 0, a.width, y);
    XFillRectangle(display, window, gc, 0, a.height - y, a.width, y);
  }
  XCloseDisplay(display);
  return 0;
}
