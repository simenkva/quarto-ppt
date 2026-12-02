// Resolves .ppt-callout leader lines whose endpoint is an element-relative
// anchor (target="name" on the div, data-ppt-anchor="name" on the target)
// rather than fixed x2/y2 percentages. When data-ppt-relx/data-ppt-rely are
// also present, the box itself is repositioned to anchor + (relx, rely),
// and the line's start point moves with it. Also narrows boxes with wrapped
// text to their longest line.
(function () {
  // Distance in slide pixels from the edge of the target to the center of the dot.
  var GAP = 12;

  function setLine(wrapper, x1, y1, x2, y2) {
    wrapper.querySelectorAll("line").forEach(function (line) {
      line.setAttribute("x1", x1);
      line.setAttribute("y1", y1);
      line.setAttribute("x2", x2);
      line.setAttribute("y2", y2);
    });
  }

  // A box with wrapped text is as wide as its maximum width, even if every
  // line is shorter. Narrow it to the longest line. Boxes with a fixed width
  // (dx) or with anything but plain paragraphs are left alone.
  function fitBoxes(section) {
    if (!section || !section.offsetWidth) return;
    var scale = section.getBoundingClientRect().width / section.offsetWidth;
    section.querySelectorAll("[data-ppt-fit] > .ppt-callout-box").forEach(function (box) {
      if (box.querySelector(":scope > :not(p), .math, math, mjx-container, img, svg")) return;
      box.style.width = "";
      var left = Infinity;
      var right = -Infinity;
      var walker = document.createTreeWalker(box, NodeFilter.SHOW_TEXT);
      var range = document.createRange();
      while (walker.nextNode()) {
        if (!walker.currentNode.data.trim()) continue;
        range.selectNodeContents(walker.currentNode);
        Array.prototype.forEach.call(range.getClientRects(), function (rect) {
          left = Math.min(left, rect.left);
          right = Math.max(right, rect.right);
        });
      }
      if (right <= left) return;
      var style = getComputedStyle(box);
      var edges =
        parseFloat(style.paddingLeft) + parseFloat(style.paddingRight) +
        parseFloat(style.borderLeftWidth) + parseFloat(style.borderRightWidth);
      // A little extra for padding around inline code and rounding.
      var width = (right - left) / scale + edges + 12;
      if (width < box.offsetWidth) box.style.width = Math.ceil(width) + "px";
    });
  }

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

      // Everything below is in percent of the slide, except where noted.
      var cx = ((targetRect.left + targetRect.width / 2 - sectionRect.left) / sectionRect.width) * 100;
      var cy = ((targetRect.top + targetRect.height / 2 - sectionRect.top) / sectionRect.height) * 100;
      var bx = parseFloat(line.getAttribute("x1"));
      var by = parseFloat(line.getAttribute("y1"));

      if (wrapper.hasAttribute("data-ppt-relx") || wrapper.hasAttribute("data-ppt-rely")) {
        var box = wrapper.querySelector(".ppt-callout-box");
        if (box) {
          bx = cx + (parseFloat(wrapper.getAttribute("data-ppt-relx")) || 0);
          by = cy + (parseFloat(wrapper.getAttribute("data-ppt-rely")) || 0);
          box.style.left = bx + "%";
          box.style.top = by + "%";
        }
      }

      // End the line just outside the target, at the middle of one side, so
      // that it does not cover the target. Use the side that faces the box,
      // but approach words from above or below: other words are beside them.
      var gap = GAP * (sectionRect.width / section.offsetWidth); // screen pixels
      var halfWidth = ((targetRect.width / 2 + gap) / sectionRect.width) * 100;
      var halfHeight = ((targetRect.height / 2 + gap) / sectionRect.height) * 100;
      var outsideX = ((Math.abs(bx - cx) - halfWidth) / 100) * sectionRect.width;
      var outsideY = ((Math.abs(by - cy) - halfHeight) / 100) * sectionRect.height;
      var isText = target.tagName !== "IMG" && getComputedStyle(target).display === "inline";
      var x2 = cx;
      var y2 = cy;
      if (outsideY > 0 && (isText || outsideY >= outsideX)) {
        y2 += by > cy ? halfHeight : -halfHeight;
      } else if (outsideX > 0) {
        x2 += bx > cx ? halfWidth : -halfWidth;
      }
      setLine(wrapper, bx, by, x2, y2);
      var dot = wrapper.querySelector(".ppt-callout-dot");
      if (dot) {
        dot.style.left = x2 + "%";
        dot.style.top = y2 + "%";
      }
    }
  }

  function resolveCurrentSlide(deck) {
    var slide = deck.getCurrentSlide && deck.getCurrentSlide();
    if (slide) {
      fitBoxes(slide);
      resolveTargets(slide);
    }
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
    // The print view shows all slides at once, after Reveal has laid them out.
    deck.on("pdf-ready", function () {
      document.querySelectorAll(".reveal .slides section").forEach(function (section) {
        if (section.querySelector(":scope > .ppt-callout-wrapper")) {
          fitBoxes(section);
          resolveTargets(section);
        }
      });
    });
    deck.on("ready", schedule);
    deck.on("slidechanged", schedule);
    deck.on("fragmentshown", schedule);
    deck.on("fragmenthidden", schedule);
    deck.on("resize", schedule);
    window.addEventListener("resize", schedule);
    // Text moves when web fonts arrive.
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(schedule);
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
