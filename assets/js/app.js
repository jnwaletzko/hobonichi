import "phoenix_html"
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import topbar from "../vendor/topbar"

let csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
let liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken}
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#a8a29e"}, shadowColor: "rgba(0, 0, 0, .1)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// Auto-hide flash messages
window.addEventListener("phx:page-loading-stop", _info => {
  setTimeout(() => {
    document.querySelectorAll("[id^='flash-']").forEach(el => {
      if (!el.hidden) {
        el.style.transition = "opacity 500ms"
        el.style.opacity = "0"
        setTimeout(() => el.remove(), 500)
      }
    })
  }, 3000)
})

liveSocket.connect()

window.liveSocket = liveSocket
