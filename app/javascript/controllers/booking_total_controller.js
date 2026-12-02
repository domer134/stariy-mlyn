// Власний код: попередній розрахунок вартості бронювання на сторінці будинку (FR-4, FR-7).
// Остаточну суму однаково рахує сервер у моделі Booking.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkIn", "checkOut", "service", "arrival", "summary"]
  static values = { price: Number, arrivals: Object }

  connect() {
    this.update()
  }

  update() {
    const nights = this.nights()
    if (nights <= 0) {
      this.summaryTarget.textContent = "Оберіть дати, щоб побачити вартість."
      return
    }
    const stay = nights * this.priceValue
    const services = this.serviceTargets.reduce((sum, input) => sum + Number(input.dataset.price) * Math.max(Number(input.value) || 0, 0), 0)
    const transfer = this.arrivalsValue[this.arrivalTarget.value] || 0
    const total = stay + services + transfer
    const rows = [
      [`Проживання: ${nights} × ${this.money(this.priceValue)}`, stay],
      ["Додаткові послуги", services],
      ["Трансфер", transfer]
    ].filter(([, value], i) => i === 0 || value > 0)
    this.summaryTarget.innerHTML = rows.map(([label, value]) => `<div class="sum-row"><span>${label}</span><b>${this.money(value)}</b></div>`).join("") +
      `<div class="sum-row total"><span>Разом</span><b>${this.money(total)}</b></div>` +
      `<div class="sum-row muted"><span>Передоплата 30 %</span><span>${this.money(Math.round(total * 0.3))}</span></div>`
  }

  nights() {
    const from = new Date(this.checkInTarget.value)
    const to = new Date(this.checkOutTarget.value)
    if (isNaN(from) || isNaN(to)) return 0
    return Math.round((to - from) / 86400000)
  }

  money(value) {
    return `${Math.round(value).toLocaleString("uk-UA").replace(/ /g, " ")} грн`
  }
}
