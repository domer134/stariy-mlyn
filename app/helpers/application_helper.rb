# Файл згенеровано `rails new`; хелпери нижче написано власноруч
module ApplicationHelper
  STATUS_CLASSES = { "Заявка" => "st-request", "Підтверджено" => "st-confirmed", "Проживання" => "st-stay",
                     "Завершено" => "st-done", "Скасовано" => "st-cancel" }.freeze
  MONTHS = %w[Січень Лютий Березень Квітень Травень Червень Липень Серпень Вересень Жовтень Листопад Грудень].freeze

  # Нерозривні пробіли, щоб сума не розривалася між рядками
  def money(value)
    number_to_currency(value, unit: "грн", format: "%n %u", precision: 0, delimiter: " ")
  end

  def ua_date(date)
    date ? l(date, format: :long) : "—"
  end

  def month_title(month)
    "#{MONTHS[month.month - 1]} #{month.year}"
  end

  def nights_word(n)
    return "#{n} ніч" if n % 10 == 1 && n % 100 != 11
    return "#{n} ночі" if (2..4).cover?(n % 10) && !(12..14).cover?(n % 100)
    "#{n} ночей"
  end

  def status_badge(status)
    tag.span(status, class: "badge #{STATUS_CLASSES[status] || "st-other"}")
  end

  # Перше фото будинку; якщо фото ще не завантажено — SVG-ілюстрація
  def house_cover(house, css: "house-picture")
    photo = house.photos.first if house.persisted?
    photo ? image_tag(photo, class: "#{css} photo", alt: house.name, loading: "lazy") : house_picture(house, css: css)
  end

  # Рейтинг зірками: ★★★★☆
  def stars(rating)
    full = rating.to_f.round
    tag.span(("★" * full) + ("☆" * (5 - full)), class: "stars", title: "Оцінка #{rating} з 5")
  end

  # Тижні місяця з понеділка; порожні клітинки до 1-го числа і після останнього — nil
  def month_weeks(month)
    days = Array.new(month.cwday - 1) + (month..month.end_of_month).to_a
    days += Array.new((7 - days.size % 7) % 7)
    days.each_slice(7).to_a
  end

  # Ілюстрація будинку (SVG), колір береться з теми будинку
  def house_picture(house, css: "house-picture")
    tag.svg(class: css, viewBox: "0 0 320 200", role: "img", "aria-label": house.name) do
      safe_join([
        tag.rect(width: 320, height: 200, fill: "#E7E1D3"),
        tag.circle(cx: 262, cy: 46, r: 22, fill: "#F2C46D"),
        tag.path(d: "M0 160 Q80 120 160 150 T320 140 V200 H0Z", fill: "#9DB38E"),
        tag.path(d: "M70 112 L160 52 L250 112Z", fill: house.theme),
        tag.rect(x: 86, y: 110, width: 148, height: 62, fill: "#F6F1E7"),
        tag.rect(x: 146, y: 130, width: 28, height: 42, fill: house.theme),
        tag.rect(x: 102, y: 124, width: 28, height: 22, fill: "#7FA7C4"),
        tag.rect(x: 190, y: 124, width: 28, height: 22, fill: "#7FA7C4"),
        tag.circle(cx: 52, cy: 140, r: 26, fill: "none", stroke: "#6B4F33", "stroke-width": 6),
        tag.path(d: "M52 114 V166 M26 140 H78 M34 122 L70 158 M70 122 L34 158", stroke: "#6B4F33", "stroke-width": 4)
      ])
    end
  end
end
