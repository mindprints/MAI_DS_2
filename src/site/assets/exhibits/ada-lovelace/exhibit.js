'use strict';

const zoom = document.querySelector('#magnification');
const viewport = document.querySelector('.scan-window');
const help = document.querySelector('#pan-help');

function setZoom() {
  const scale = Number(zoom.value);
  viewport.style.setProperty('--zoom', `${scale}%`);
  if (scale === 100) {
    viewport.removeAttribute('tabindex');
    viewport.removeAttribute('aria-describedby');
    viewport.scrollTo(0, 0);
    help.hidden = true;
  } else {
    viewport.tabIndex = 0;
    viewport.setAttribute('aria-describedby', 'pan-help scan-caption');
    help.hidden = false;
  }
}

zoom.closest('.zoom').hidden = false;
zoom.addEventListener('change', setZoom);
setZoom();
