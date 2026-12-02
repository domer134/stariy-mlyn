# Файл згенеровано `rails new`; демонстраційні дані нижче написано власноруч.
# Облікові записи для перевірки (лише навчальні тестові дані):
#   адміністратор admin@stariy-mlyn.test / Admin12345
#   менеджер      manager@stariy-mlyn.test / Manager12345
#   клієнт        client@stariy-mlyn.test / Client12345
[BookingStatusChange, Review, ContactMessage, BookingService, Payment, Booking, Service, User].each(&:delete_all)
House.find_each { |h| h.photos.purge }
House.delete_all

photos_dir = Rails.root.join("db/seed_photos")
attach = lambda do |house, names|
  names.each do |name|
    house.photos.attach(io: File.open(photos_dir.join("#{name}.jpg")), filename: "#{name}.jpg", content_type: "image/jpeg")
  end
end

mill = House.create!(name: "Старий Млин", short: "Дерев'яний будинок біля гірської річки з піччю, каміном і терасою",
                     capacity: 8, bedrooms: 3, area: 140, price_per_night: 3500, theme: "#2E5E4E", position: 1,
                     description: "Двоповерховий зруб із трьома спальнями, кухнею та вітальнею з кахельною піччю.\n" \
                                  "Тераса й чан стоять над самою річкою, поруч мангал і альтанка.",
                     amenities: "Кахельна піч і камін\nПовністю обладнана кухня\nДушова кабіна з гідромасажем\n" \
                                "Wi-Fi\nТераса над річкою\nМангал і альтанка\nПарковка на 3 авто")
attach.call(mill, %w[mill_1 mill_2 mill_3 mill_4 mill_5 mill_6])

upper = House.create!(name: "Над Млином", short: "Котедж на пагорбі з великою терасою та видом на гори",
                      capacity: 6, bedrooms: 2, area: 95, price_per_night: 2800, theme: "#8A5A35", position: 2,
                      description: "Котедж із двома спальнями на мансарді та кухнею-вітальнею.\n" \
                                   "Відкрита тераса вздовж усього будинку дивиться на ліс і гори.",
                      amenities: "Тераса з шезлонгами\nКухня-вітальня\nДві спальні на мансарді\nWi-Fi\nДитяче ліжечко на запит")
attach.call(upper, %w[upper_1 upper_2 upper_3 upper_4 upper_5])

chan = Service.create!(name: "Чан на дровах", price: 1500, unit: "за раз", position: 1,
                       description: "Гарячий чан із травами на терасі над річкою, до 6 осіб, 3 години.")
sauna = Service.create!(name: "Лазня", price: 600, unit: "за годину", position: 2,
                        description: "Дров'яна лазня з купіллю, рушники й простирадла включено.")
breakfast = Service.create!(name: "Сніданок", price: 220, unit: "на особу", position: 3,
                            description: "Домашній сніданок із місцевих продуктів, подається в будинок.")
Service.create!(name: "Прокат велосипедів", price: 400, unit: "за добу", position: 4,
                description: "Гірські велосипеди для прогулянок долиною, шолом у комплекті.")
Service.create!(name: "Екскурсія до водоспаду", price: 350, unit: "на особу", position: 5,
                description: "Піша прогулянка з провідником, близько 3 годин.")

admin = User.create!(name: "Адміністратор", email: "admin@stariy-mlyn.test", phone: "+380670000001",
                     password: "Admin12345", role: "admin")
manager = User.create!(name: "Менеджер Марія", email: "manager@stariy-mlyn.test", phone: "+380670000002",
                       password: "Manager12345", role: "manager")
client = User.create!(name: "Іван Петренко", email: "client@stariy-mlyn.test", phone: "+380501112233",
                      password: "Client12345", role: "customer")
olena = User.create!(name: "Олена Коваль", email: "olena@stariy-mlyn.test", phone: "+380671234567",
                     password: "Olena12345", role: "customer")
andriy = User.create!(name: "Андрій Мельник", email: "andriy@stariy-mlyn.test", phone: "+380932223344",
                      password: "Andriy12345", role: "customer")

today = Date.current
# Бронювання в минулому створюються як завершені, тому перевірка дати заїзду для них не діє (джерело не «Сайт»)
book = lambda do |house, from, nights, attrs, services = {}|
  booking = Booking.new({ house: house, check_in: from, check_out: from + nights, guests: 4, changed_by: manager }.merge(attrs))
  booking.select_services(services.transform_keys(&:id))
  booking.save!
  booking
end

done = book.call(mill, today - 40, 3, { guest_name: "Олена Коваль", phone: "+380671234567", user: olena,
                                        status: "Завершено", source: "Телефон", arrival: "Трансфер з Івано-Франківська",
                                        arrival_time: "14:00" }, { chan => 1, breakfast => 8 })
done.payments.create!(amount: done.total, paid_on: today - 43, kind: "Передоплата", pay_method: "Переказ")
done.create_review!(user: olena, rating: 5, status: "Опубліковано",
                    body: "Неймовірне місце! Чан над річкою ввечері — найкраще, що було за відпустку. Будинок теплий і чистий.")

done2 = book.call(upper, today - 25, 2, { guest_name: "Андрій Мельник", phone: "+380932223344", user: andriy,
                                          status: "Завершено", source: "Booking.com", guests: 2 }, { sauna => 2 })
done2.payments.create!(amount: done2.total, paid_on: today - 25, kind: "Передоплата", pay_method: "Картка", card_last4: "1111")
done2.create_review!(user: andriy, rating: 4, status: "Опубліковано",
                     body: "Гарний котедж із чудовим видом на гори. Тераса велика, на кухні є все потрібне.")

done3 = book.call(mill, today - 15, 2, { guest_name: "Іван Петренко", phone: "+380501112233", user: client,
                                         status: "Завершено", source: "Телефон", guests: 3 }, { sauna => 1 })
done3.payments.create!(amount: done3.total, paid_on: today - 15, kind: "Передоплата", pay_method: "Готівка")
done4 = book.call(upper, today - 8, 2, { guest_name: "Іван Петренко", phone: "+380501112233", user: client,
                                         status: "Завершено", source: "Месенджер", guests: 2 })
done4.payments.create!(amount: done4.total, paid_on: today - 8, kind: "Доплата", pay_method: "Готівка")
done4.create_review!(user: client, rating: 5, status: "На модерації",
                     body: "Зупинялися вдвох на вихідні. Тихо, затишно, зранку на терасі туман над лісом.")

# Це бронювання проходить статуси покроково, щоб в історії було видно кожну зміну
stay = book.call(upper, today - 1, 3, { guest_name: "Марта Новак", phone: "+380731112200", status: "Заявка",
                                        source: "Booking.com", guests: 2, changed_by: nil }, { breakfast => 6 })
stay.payments.create!(amount: 2900, paid_on: today - 6, kind: "Передоплата", pay_method: "Переказ")
stay.changed_by = manager
stay.update!(status: "Підтверджено")
stay.update!(status: "Проживання")

conf = book.call(mill, today + 3, 2, { guest_name: "Іван Петренко", phone: "+380501112233", status: "Підтверджено",
                                       source: "Сайт", user: client, email: "client@stariy-mlyn.test",
                                       arrival: "Трансфер від вокзалу Коломиї", arrival_time: "12:30",
                                       payment_method: "Карткою онлайн" }, { chan => 1 })
conf.payments.create!(amount: conf.prepayment_amount, paid_on: today - 2, kind: "Передоплата", pay_method: "Картка", card_last4: "4242")

book.call(mill, today + 9, 2, { guest_name: "Наталія Бойко", phone: "+380665556677", status: "Заявка", source: "Сайт", guests: 6 },
          { breakfast => 12 })
book.call(upper, today + 5, 3, { guest_name: "Сергій Ткачук", phone: "+380503334455", status: "Заявка", source: "Сайт", guests: 3,
                                 arrival: "Трансфер з Івано-Франківська", arrival_time: "16:00" })
book.call(upper, today + 14, 3, { guest_name: "Тарас Гнатюк", phone: "+380677778899", status: "Підтверджено",
                                  source: "Месенджер", guests: 4 }, { sauna => 2, chan => 1 })
book.call(mill, today + 20, 4, { guest_name: "Ірина Савчук", phone: "+380989990011", status: "Підтверджено",
                                 source: "Телефон", guests: 8 })
book.call(upper, today + 30, 2, { guest_name: "Оксана Лисенко", phone: "+380951230099", status: "Скасовано", source: "Сайт" })
book.call(upper, today + 40, 3, { guest_name: "Іван Петренко", phone: "+380501112233", status: "Заявка", source: "Сайт",
                                  user: client, guests: 2, payment_method: "Карткою онлайн" }, { sauna => 1, breakfast => 6 })

ContactMessage.create!(name: "Оксана Лисенко", email: "oksana@example.com", subject: "Трансфер",
                       body: "Чи можна замовити трансфер на 22:00, якщо потяг до Коломиї приходить пізно?")
ContactMessage.create!(user: client, name: client.name, email: client.email, phone: client.phone,
                       subject: "Додаткові послуги", body: "Чи можна додати чан на другий вечір нашого бронювання?",
                       status: "Відповідь надано", reply: "Так, додамо чан на другий вечір, оплата на місці — 1 500 грн.",
                       replied_by: manager, replied_at: 1.day.ago)
ContactMessage.create!(name: "Віктор", email: "viktor@example.com", subject: "Питання щодо бронювання",
                       body: "Чи можна приїхати з собакою середнього розміру?", status: "Закрито")

puts "Будинків: #{House.count}, фото: #{ActiveStorage::Attachment.count}, послуг: #{Service.count}, " \
     "користувачів: #{User.count}, бронювань: #{Booking.count}, оплат: #{Payment.count}, відгуків: #{Review.count}, " \
     "звернень: #{ContactMessage.count}"
