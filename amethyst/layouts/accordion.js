// Accordion layout for Amethyst — an AeroSpace-style accordion.
//
// Every window is full screen. The focused window sits on top, inset by
// `padding` on the side(s) where a neighbour exists, so you see a sliver of
// the window before/after it in the stack. Switching focus (mod1+h / mod1+l)
// slides through the stack the way `layout accordion` did in AeroSpace.
//
// File name is the layout key: this is `accordion`, so it is enabled by
// listing "accordion" under `layouts:` in amethyst.yml, and gets the hotkey
// command `select-accordion-layout`.
//
// AXIS controls where the sliver shows:
//   "horizontal" -> neighbours peek on the left/right (wide monitors)
//   "vertical"   -> neighbours peek on the top/bottom (tall monitors)
var AXIS = "horizontal";

// Matches AeroSpace's `accordion-padding = 30`.
var DEFAULT_PADDING = 30;
var PADDING_STEP = 10;
var MAX_PADDING = 300;

function layout() {
  return {
    name: "Accordion",

    initialState: {
      padding: DEFAULT_PADDING
    },

    commands: {
      // mod1 + = : more peek
      expandMain: {
        description: "Increase accordion padding",
        updateState: function(state) {
          return { padding: Math.min(state.padding + PADDING_STEP, MAX_PADDING) };
        }
      },
      // mod1 + - : less peek
      shrinkMain: {
        description: "Decrease accordion padding",
        updateState: function(state) {
          return { padding: Math.max(state.padding - PADDING_STEP, 0) };
        }
      },
      // mod1 + 0 : back to the default peek
      command1: {
        description: "Reset accordion padding",
        updateState: function() {
          return { padding: DEFAULT_PADDING };
        }
      }
    },

    getFrameAssignments: function(windows, screenFrame, state) {
      var frames = {};

      if (windows.length === 0) {
        return frames;
      }

      var focusedIndex = -1;
      for (var i = 0; i < windows.length; i++) {
        if (windows[i].isFocused) {
          focusedIndex = i;
          break;
        }
      }
      if (focusedIndex === -1) {
        focusedIndex = 0;
      }

      var padding = windows.length > 1 ? state.padding : 0;

      for (var j = 0; j < windows.length; j++) {
        var isFocused = j === focusedIndex;
        // Only the focused window gets inset; the others stay full size behind
        // it, which is what produces the sliver along the inset edges.
        var before = isFocused && focusedIndex > 0 ? padding : 0;
        var after = isFocused && focusedIndex < windows.length - 1 ? padding : 0;

        if (AXIS === "vertical") {
          frames[windows[j].id] = {
            x: screenFrame.x,
            y: screenFrame.y + before,
            width: screenFrame.width,
            height: screenFrame.height - before - after,
            unconstrainedDimension: "vertical"
          };
        } else {
          frames[windows[j].id] = {
            x: screenFrame.x + before,
            y: screenFrame.y,
            width: screenFrame.width - before - after,
            height: screenFrame.height
          };
        }
      }

      return frames;
    },

    updateWithChange: function(change, state) {
      return state;
    },

    recommendMainPaneRatio: function(ratio, state) {
      return state;
    }
  };
}
