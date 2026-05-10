(deffunction member (?item $?list)
    (if (lexemep ?item)
        then (bind ?item (lowcase ?item)))
    (member$ ?item ?list))

(deffunction ask-question (?question $?allowed-values)
    (printout t ?question)
    (bind ?answer (read))
    (if (lexemep ?answer)
        then (bind ?answer (lowcase ?answer)))
    (while (not (member ?answer ?allowed-values)) do
        (printout t ?question)
        (bind ?answer (read))
        (if (lexemep ?answer)
            then (bind ?answer (lowcase ?answer))))
    ?answer)

(deffunction yesno (?question)
    (bind ?response (ask-question ?question да нет д н))
    (if (or (eq ?response да) (eq ?response д))
        then да
        else нет))

(defrule restart-system
    ?r <- (restart)
    =>
    (retract ?r)
    (printout t "Хотите провести новую диагностику? (да/нет): ")
    (bind ?answer (read))
    (if (or (eq ?answer да) (eq ?answer д)) then
    (reset)
        (assert (indicator (yesno "Индикатор сетевой карты горит или мигает? (да/нет) - ")))
    else
        (printout t crlf "Диагностика завершена!" crlf)
        (halt)))

(defrule print-rec
    (declare (salience 1000))
    ?rec <- (rec ?solution)
    =>
    (printout t crlf crlf "=== РЕЗУЛЬТАТ ДИАГНОСТИКИ ===" crlf)
    (printout t "Рекомендация: " ?solution crlf crlf)
    (retract ?rec)
    (assert (restart)))

(defrule start-system ""
    (not (indicator ?))
    (not (rec ?))
    (not (restart ?)) =>
    (printout t crlf "=== ЭКСПЕРТНАЯ СИСТЕМА ДИАГНОСТИКИ DHCP ===" crlf)
    (printout t "Основана на стандарте RFC 2131" crlf crlf)
    (assert (indicator (yesno "Индикатор сетевой карты горит или мигает? (да/нет) - "))))

;;; Основные правила диагностики

(defrule indicator-net ""
    (indicator нет)
    (not (rec ?)) =>
    (assert (rec "Проверьте физическое подключение кабеля к ПК и роутеру. Попробуйте другой кабель.")))

(defrule indicator-da ""
    (indicator да)
    (not (rec ?)) =>
    (assert (ip-zero (yesno "IP-адрес равен 0.0.0.0? (да/нет) - "))))

(defrule ip-zero-da ""
    (ip-zero да)
    (not (rec ?)) =>
    (assert (rec "DHCP-клиент не запущен. Включите сетевой адаптер в настройках ОС.")))

(defrule ip-zero-net ""
    (ip-zero нет)
    (not (rec ?)) =>
    (assert (apipa (yesno "IP-адрес находится в диапазоне 169.254.X.X? (да/нет) - "))))

(defrule apipa-net ""
    (apipa нет)
    (not (rec ?)) =>
    (assert (static-ip (yesno "IP-адрес является статическим? (да/нет) - "))))

(defrule static-ip-da ""
    (static-ip да)
    (not (rec ?)) =>
    (assert (rec "На устройстве настроен статический IP. Для использования DHCP выберите 'Получить IP-адрес автоматически'.")))

(defrule static-ip-net ""
    (static-ip нет)
    (not (rec ?)) =>
    (assert (rec "IP-адрес получен корректно. Проблема не в DHCP. Ищите причину в DNS, шлюзе или подключении к интернету.")))

(defrule apipa-da ""
    (apipa да)
    (not (rec ?)) =>
    (assert (one-device (yesno "Проблема наблюдается только на этом одном компьютере? (да/нет) - "))))

;;; Ветка клиента (проблема на одном ПК)

(defrule one-device-da ""
    (one-device да)
    (not (rec ?)) =>
    (assert (dhcp-service (yesno "Служба 'DHCP-клиент' запущена? (да/нет) - "))))

(defrule dhcp-service-net ""
    (dhcp-service нет)
    (not (rec ?)) =>
    (assert (rec "Запустите службу 'DHCP-клиент' и установите для нее тип запуска 'Автоматически'.")))

(defrule dhcp-service-da ""
    (dhcp-service да)
    (not (rec ?)) =>
    (assert (ipconfig-release (yesno "Команда 'ipconfig /release' выполняется без ошибок? (да/нет) - "))))

(defrule ipconfig-release-net ""
    (ipconfig-release нет)
    (not (rec ?)) =>
    (assert (rec "Сетевой адаптер отключен или неисправен. Включите его в 'Сетевых подключениях'.")))

(defrule ipconfig-release-da ""
    (ipconfig-release да)
    (not (rec ?)) =>
    (assert (ipconfig-renew (yesno "Команда 'ipconfig /renew' завершается успешно? (да/нет) - "))))

(defrule ipconfig-renew-da ""
    (ipconfig-renew да)
    (not (rec ?)) =>
    (assert (rec "Проблема была во временном сбое или кэше. IP-адрес должен быть получен.")))

(defrule ipconfig-renew-net ""
    (ipconfig-renew нет)
    (not (rec ?)) =>
    (assert (firewall (yesno "Отключение брандмауэра и антивируса на время помогает получить адрес? (да/нет) - "))))

(defrule firewall-da ""
    (firewall да)
    (not (rec ?)) =>
    (assert (rec "Межсетевой экран блокирует DHCP-запросы. Настройте исключения для UDP-портов 67/68.")))

(defrule firewall-net ""
    (firewall нет)
    (not (rec ?)) =>
    (assert (auto-ip (yesno "В настройках сетевого адаптера выбрано 'Получить IP-адрес автоматически'? (да/нет) - "))))

(defrule auto-ip-net ""
    (auto-ip нет)
    (not (rec ?)) =>
    (assert (rec "Включите опцию 'Получить IP-адрес автоматически' в свойствах адаптера.")))

(defrule auto-ip-da ""
    (auto-ip да)
    (not (rec ?)) =>
    (assert (rec "Возможна сложная программная или аппаратная неисправность. Попробуйте обновить драйверы, проверить ПК на другом рабочем месте или загрузиться с LiveOS.")))

;;; Ветка сервера (проблема на всех устройствах)

(defrule one-device-net ""
    (one-device нет)
    (not (rec ?)) =>
    (assert (other-router (yesno "Вы можете получить IP-адрес, подключившись к другому роутеру? (да/нет) - "))))

(defrule other-router-net ""
    (other-router нет)
    (not (rec ?)) =>
    (assert (rec "Проблема на стороне клиентских устройств. Проверьте их настройки массово.")))

(defrule other-router-da ""
    (other-router да)
    (not (rec ?)) =>
    (assert (web-interface (yesno "Вы можете войти в веб-интерфейс проблемного роутера? (да/нет) - "))))

(defrule web-interface-net ""
    (web-interface нет)
    (not (rec ?)) =>
    (assert (rec "Роутер не отвечает. Выполните его полную перезагрузку (отключите питание на 30 секунд).")))

(defrule web-interface-da ""
    (web-interface да)
    (not (rec ?)) =>
    (assert (dhcp-enabled (yesno "DHCP-сервер включен в настройках роутера? (да/нет) - "))))

(defrule dhcp-enabled-net ""
    (dhcp-enabled нет)
    (not (rec ?)) =>
    (assert (rec "Включите DHCP-сервер в настройках LAN/DHCP вашего роутера.")))

(defrule dhcp-enabled-da ""
    (dhcp-enabled да)
    (not (rec ?)) =>
    (assert (pool-correct (yesno "Настроен ли корректный диапазон адресов (пул) в настройках DHCP? (да/нет) - "))))

(defrule pool-correct-net ""
    (pool-correct нет)
    (not (rec ?)) =>
    (assert (rec "Настройте диапазон адресов для раздачи (например, 192.168.1.100 - 192.168.1.200).")))

(defrule pool-correct-da ""
    (pool-correct да)
    (not (rec ?)) =>
    (assert (static-conflict (yesno "Есть ли в сети устройства со статическим IP, входящим в DHCP-пул? (да/нет) - "))))

(defrule static-conflict-da ""
    (static-conflict да)
    (not (rec ?)) =>
    (assert (rec "Конфликт IP-адресов. Назначьте статическим устройствам адреса вне пула или настройте резервирование в роутере.")))

(defrule static-conflict-net ""
    (static-conflict нет)
    (not (rec ?)) =>
    (assert (pool-full (yesno "Количество устройств в сети превышает размер DHCP-пула? (да/нет) - "))))

(defrule pool-full-da ""
    (pool-full да)
    (not (rec ?)) =>
    (assert (rec "DHCP-пул исчерпан. Увеличьте диапазон адресов в настройках роутера.")))

(defrule pool-full-net ""
    (pool-full нет)
    (not (rec ?)) =>
    (assert (rec "Критический сбой в работе роутера. Выполните сброс настроек к заводским и настройте его заново.")))
