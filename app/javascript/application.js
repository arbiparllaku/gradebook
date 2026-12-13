function setupSemesterFilter() {
  const select = document.getElementById("semester-filter")
  const table = document.getElementById("course-table")
  if (!select || !table) return

  select.addEventListener("change", () => {
    let visible = 0
    table.querySelectorAll("tbody tr[data-semester]").forEach((row) => {
      const show = select.value === "" || row.dataset.semester === select.value
      row.hidden = !show
      if (show) visible++
    })
    document.getElementById("no-courses-row").hidden = visible > 0
  })
}

function escapeHtml(text) {
  const div = document.createElement("div")
  div.textContent = text
  return div.innerHTML
}

function renderStatistics(data) {
  const s = data.statistics
  if (!s.count) return `<p>No grades have been recorded for ${escapeHtml(data.course)} yet.</p>`
  return `
    <p>${escapeHtml(data.course)}</p>
    <table>
      <tr><th>Count</th><td>${s.count}</td></tr>
      <tr><th>Min</th><td>${s.min}</td></tr>
      <tr><th>Max</th><td>${s.max}</td></tr>
      <tr><th>Mean</th><td>${s.mean}</td></tr>
      <tr><th>Std. dev.</th><td>${s.std_dev}</td></tr>
    </table>`
}

function setupStatisticsPopup() {
  const dialog = document.getElementById("statistics-modal")
  if (!dialog) return
  const body = document.getElementById("statistics-body")

  document.querySelectorAll(".js-statistics").forEach((link) => {
    link.addEventListener("click", async (event) => {
      event.preventDefault()
      body.innerHTML = "<p>Loading...</p>"
      dialog.showModal()
      try {
        const response = await fetch(link.dataset.url, { headers: { Accept: "application/json" } })
        if (!response.ok) throw new Error(response.status)
        body.innerHTML = renderStatistics(await response.json())
      } catch (error) {
        body.innerHTML = "<p>Sorry, the statistics could not be loaded. Please try again.</p>"
      }
    })
  })
}

document.addEventListener("DOMContentLoaded", () => {
  setupSemesterFilter()
  setupStatisticsPopup()
})
