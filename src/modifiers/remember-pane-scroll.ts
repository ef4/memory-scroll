import MemoryScrollModifier from './memory-scroll.ts';

// The element that scrolls the content an element is in: its nearest
// ancestor that scrolls vertically, or else the document.
function scrollPane(element: Element): Element {
  for (let e = element.parentElement; e; e = e.parentElement) {
    const { overflowY } = getComputedStyle(e);
    if (overflowY === 'auto' || overflowY === 'scroll') {
      return e;
    }
  }
  return document.scrollingElement ?? document.documentElement;
}

// Like memoryScroll, but for the nearest scrolling ancestor of the element
// rather than the element itself. That lets the scrolling pane outlive the
// element: put this on content that comes and goes inside a long-lived pane
// (say, each route's page in a layout's pane, or content that renders only
// once it's loaded), and the pane's position for the key is restored when
// the content renders, which is when there's something to scroll back to.
export default class RememberPaneScroll extends MemoryScrollModifier {
  protected scrollingElement(ownElement: Element): Element {
    return scrollPane(ownElement);
  }

  protected eventElement(
    ownElement: Element,
  ): Pick<Element, 'addEventListener' | 'removeEventListener'> {
    const pane = scrollPane(ownElement);
    // the document's own scrolling fires its scroll events at the document
    return pane === document.scrollingElement ||
      pane === document.documentElement
      ? document
      : pane;
  }
}
