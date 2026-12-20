const themes = ["dark", "light"]
const stored = localStorage.getItem("theme")
const preferred = matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark"

function currentTheme() {
  return document.documentElement.dataset.theme
}

function showShot(image, shot) {
  image.dataset.shot = shot
  image.src = `shots/${shot}-${currentTheme()}.webp`
}

function press(group, value) {
  for (const button of document.querySelectorAll(`[data-pick="${group}"]`))
    button.setAttribute("aria-pressed", button.value === value)
}

const picks = {
  theme(theme) {
    localStorage.setItem("theme", theme)
    applyTheme(theme)
  },
  machine(shot) {
    for (const view of document.querySelectorAll("[data-machine]")) view.hidden = view.dataset.machine !== shot
  },
  kind(kind) {
    for (const card of document.querySelectorAll(".grid .card")) card.hidden = kind !== "all" && card.dataset.kind !== kind
  },
}

function applyTheme(theme) {
  document.documentElement.dataset.theme = theme
  for (const image of document.querySelectorAll("img[data-shot]")) showShot(image, image.dataset.shot)
  press("theme", theme)
}

async function copy(button) {
  const label = button.querySelector("code")
  const text = label.textContent
  await navigator.clipboard.writeText(button.dataset.copy)
  label.textContent = "Copied"
  setTimeout(() => (label.textContent = text), 1500)
}

function revealCurrent(list) {
  const current = list.querySelector('[aria-current="page"], [aria-pressed="true"]')
  if (!current || list.scrollWidth <= list.clientWidth) return
  const item = current.getBoundingClientRect()
  const box = list.getBoundingClientRect()
  list.scrollLeft += item.left - box.left - (box.width - item.width) / 2
}

document.documentElement.dataset.theme = themes.includes(stored) ? stored : preferred

addEventListener("DOMContentLoaded", () => {
  applyTheme(currentTheme())
  for (const button of document.querySelectorAll("[data-pick]"))
    button.addEventListener("click", () => {
      press(button.dataset.pick, button.value)
      picks[button.dataset.pick](button.value)
    })
  for (const button of document.querySelectorAll("[data-copy]")) button.addEventListener("click", () => copy(button))
  for (const list of document.querySelectorAll(".side")) revealCurrent(list)
})
