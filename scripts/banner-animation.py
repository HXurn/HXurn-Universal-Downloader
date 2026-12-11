import time
import shutil

ART = [
    "   :====-:         :::::::",
    "  :%::::=*     :-=+==========-:",
    "  :*=:  :#  :=+=-:@=:      ::-+=:",
    "    -=+- #-:*-:  ++-===-:::::-++*:",
    "      -%:::-%  :*+   :-+*====@- -#:",
    "       =*:  =+:+=      =+    =*  #-",
    "        :===--+*-:::   #-     *= #-",
    "        -=-=#: :=-=====#=--:::-%=+-+-:",
    "       =*:-#:  =+------:--===+--*:==-:",
    "       #- ++  :%::---=====-=:+- =*",
    "     -*=:++:::++          :%-=#: *= :",
    "     -=--+=====:          :==:====-",
]

COLORS = [51, 45, 39, 99, 135, 171, 213,
          51, 45, 39, 99, 135]

def resize_art(scale):
    width = max(map(len, ART))
    height = len(ART)
    new_w = max(1, round(width * scale))
    new_h = max(1, round(height * scale))
    result = []

    for y in range(new_h):
        sy = min(height - 1, int(y / scale))
        line = ""
        for x in range(new_w):
            sx = min(width - 1, int(x / scale))
            line += ART[sy][sx] if sx < len(ART[sy]) else " "
        result.append((line.rstrip(), COLORS[sy]))

    return result

def show_frame(scale):
    terminal_width = shutil.get_terminal_size((70, 24)).columns
    print("\033[H\033[2J", end="")

    for line, color in resize_art(scale):
        left = max(0, (terminal_width - len(line)) // 2)
        print(" " * left + f"\033[38;5;{color}m{line}\033[0m")

if __name__ == "__main__":
    frames = [0.85, 0.95, 1.0, 1.10, 1.20,
              1.10, 1.0, 0.95, 0.85, 1.0]

    for scale in frames:
        show_frame(scale)
        time.sleep(0.15)

    show_frame(1.0)
