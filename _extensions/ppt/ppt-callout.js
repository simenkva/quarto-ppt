// Resolves .ppt-callout leader lines whose endpoint is an element-relative
// anchor (target="name" on the div, data-ppt-anchor="name" on the target)
// rather than fixed x2/y2 percentages. When data-ppt-relx/data-ppt-rely are
// also present, the box itself is repositioned to anchor + (relx, rely),
// and the line's start point moves with it. Only loaded when at least one
// callout in the document uses `target`.
(function () {
  function resolveTargets(section) {
    if (!section) return;
    var wrappers = section.querySelectorAll("[data-ppt-target]");
    for (var i = 0; i < wrappers.length; i++) {
      var wrapper = wrappers[i];
      var name = wrapper.getAttribute("data-ppt-target");
      var line = wrapper.querySelector(".ppt-callout-line");
      if (!line) continue;

      var target = null;
      var candidates = section.querySelectorAll("[data-ppt-anchor]");
      for (var j = 0; j < candidates.length; j++) {
        if (candidates[j].getAttribute("data-ppt-anchor") === name) {
          target = candidates[j];
          break;
        }
      }
      if (!target) {
        console.warn(
          'ppt-callout: no element with data-ppt-anchor="' + name + '" found on this slide.'
        );
        continue;
      }

      var sectionRect = section.getBoundingClientRect();
      if (sectionRect.width === 0 || sectionRect.height === 0) continue;
      var targetRect = target.getBoundingClientRect();

      var x2 = ((targetRect.left + targetRect.width / 2 - sectionRect.left) / sectionRect.width) * 100;
      var y2 = ((targetRect.top + targetRect.height / 2 - sectionRect.top) / sectionRect.height) * 100;
      line.setAttribute("x2", x2);
      line.setAttribute("y2", y2);

      if (wrapper.hasAttribute("data-ppt-relx") || wrapper.hasAttribute("data-ppt-rely")) {
        var box = wrapper.querySelector(".ppt-callout-box");
        if (box) {
          var relx = parseFloat(wrapper.getAttribute("data-ppt-relx")) || 0;
          var rely = parseFloat(wrapper.getAttribute("data-ppt-rely")) || 0;
          var bx = x2 + relx;
          var by = y2 + rely;
          box.style.left = bx + "%";
          box.style.top = by + "%";
          line.setAttribute("x1", bx);
          line.setAttribute("y1", by);
        }
      }
    }
  }

  function resolveCurrentSlide(deck) {
    var slide = deck.getCurrentSlide && deck.getCurrentSlide();
    if (slide) resolveTargets(slide);
  }

  function init(deck) {
    var scheduled = false;
    function schedule() {
      if (scheduled) return;
      scheduled = true;
      requestAnimationFrame(function () {
        scheduled = false;
        resolveCurrentSlide(deck);
      });
    }
    deck.on("ready", schedule);
    deck.on("slidechanged", schedule);
    deck.on("fragmentshown", schedule);
    deck.on("fragmenthidden", schedule);
    deck.on("resize", schedule);
    window.addEventListener("resize", schedule);
    if (deck.isReady && deck.isReady()) schedule();
  }

  function whenRevealReady() {
    if (window.Reveal && typeof window.Reveal.on === "function") {
      init(window.Reveal);
    } else if (document.readyState === "loading") {
      document.addEventListener("DOMContentLoaded", whenRevealReady);
    } else {
      // DOM already parsed but the Reveal global isn't defined yet; retry shortly.
      setTimeout(whenRevealReady, 20);
    }
  }

  whenRevealReady();
})();
