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
    (printout t "Хотите выбрать другую пиццу? (да/нет): ")
    (bind ?answer (read))
    (if (or (eq ?answer да) (eq ?answer д)) then
    (reset)
        (assert (size-large (yesno "Пицца большого размера? (35-40см) (да/нет) - ")))
    else
        (printout t crlf "Приятного аппетита!" crlf)
        (halt)))

(defrule print-rec
    (declare (salience 1000))
    ?rec <- (rec ?pizza)
    =>
    (printout t crlf crlf "=== ВАША ИДЕАЛЬНАЯ ПИЦЦА ===" crlf)
    (printout t "Рекомендуем: " ?pizza crlf crlf)
    (retract ?rec)
    (assert (restart)))

(defrule start-system ""
    (not (size-large ?))
    (not (rec ?))
    (not (restart ?)) =>
    (printout t crlf "=== ВЫБОР ИДЕАЛЬНОЙ ПИЦЦЫ ===" crlf)
    (printout t "Ответьте на несколько вопросов" crlf crlf)
    (assert (size-large (yesno "Пицца большого размера? (35-40см) (да/нет) - "))))

;;; Основные правила выбора пиццы

(defrule size-large-no ""
    (size-large нет)
    (not (rec ?)) =>
    (assert (size-medium (yesno "Пицца среднего размера? (30см) (да/нет) - "))))

(defrule size-medium-no ""
    (size-medium нет)
    (not (rec ?)) =>
    (assert (dough-thin-25 (yesno "Предпочитаете тонкое тесто? (да/нет) - "))))

(defrule size-medium-yes ""
    (size-medium да)
    (not (rec ?)) =>
    (assert (dough-thin-30 (yesno "Предпочитаете тонкое тесто? (да/нет) - "))))

(defrule size-large-yes ""
    (size-large да)
    (not (rec ?)) =>
    (assert (dough-thin-40 (yesno "Предпочитаете тонкое тесто? (да/нет) - "))))

;;; Ветка для пиццы 25см
(defrule dough-thin-25-no ""
    (dough-thin-25 нет)
    (not (rec ?)) =>
    (assert (seafood-25 (yesno "Любите морепродукты? (да/нет) - "))))

(defrule dough-thin-25-yes ""
    (dough-thin-25 да)
    (not (rec ?)) =>
    (assert (meat-25 (yesno "Любите мясные начинки? (да/нет) - "))))

(defrule seafood-25-yes ""
    (seafood-25 да)
    (not (rec ?)) =>
    (assert (rec "Том ям с креветками 25см (толстое с сыром)")))

(defrule seafood-25-no ""
    (seafood-25 нет)
    (not (rec ?)) =>
    (assert (rec "С лососем и рукколой 25см (толстое с сыром)")))

(defrule meat-25-yes ""
    (meat-25 да)
    (not (rec ?)) =>
    (assert (spicy-25 (yesno "Любите острое? (да/нет) - "))))

(defrule meat-25-no ""
    (meat-25 нет)
    (not (rec ?)) =>
    (assert (veg-25 (yesno "Вегетарианская? (да/нет) - "))))

(defrule spicy-25-yes ""
    (spicy-25 да)
    (not (rec ?)) =>
    (assert (rec "Горыныч 25см (толстое с сыром) острая")))

(defrule spicy-25-no ""
    (spicy-25 нет)
    (not (rec ?)) =>
    (assert (rec "Охотничья 25см (толстое с сыром)")))

(defrule veg-25-yes ""
    (veg-25 да)
    (not (rec ?)) =>
    (assert (rec "4 сыра 25см (толстое с сыром) вегетарианская")))

(defrule veg-25-no ""
    (veg-25 нет)
    (not (rec ?)) =>
    (assert (rec "Джорджия 25см (толстое с сыром) вегетарианская")))

;;; Ветка для пиццы 30см
(defrule dough-thin-30-no ""
    (dough-thin-30 нет)
    (not (rec ?)) =>
    (assert (seafood-30 (yesno "Любите морепродукты? (да/нет) - "))))

(defrule dough-thin-30-yes ""
    (dough-thin-30 да)
    (not (rec ?)) =>
    (assert (meat-30 (yesno "Любите мясные начинки? (да/нет) - "))))

(defrule seafood-30-yes ""
    (seafood-30 да)
    (not (rec ?)) =>
    (assert (rec "Том ям с креветками 30см (толстое с сыром)")))

(defrule seafood-30-no ""
    (seafood-30 нет)
    (not (rec ?)) =>
    (assert (rec "С лососем и рукколой 30см (толстое с сыром)")))

(defrule meat-30-yes ""
    (meat-30 да)
    (not (rec ?)) =>
    (assert (spicy-30 (yesno "Любите острое? (да/нет) - "))))

(defrule meat-30-no ""
    (meat-30 нет)
    (not (rec ?)) =>
    (assert (veg-30 (yesno "Вегетарианская? (да/нет) - "))))

(defrule spicy-30-yes ""
    (spicy-30 да)
    (not (rec ?)) =>
    (assert (rec "Пепперони Пиканто 30см (толстое с сыром) острая")))

(defrule spicy-30-no ""
    (spicy-30 нет)
    (not (rec ?)) =>
    (assert (rec "Сырная с цыплёнком 30см (толстое с сыром)")))

(defrule veg-30-yes ""
    (veg-30 да)
    (not (rec ?)) =>
    (assert (rec "4 сыра 30см (толстое с сыром) вегетарианская")))

(defrule veg-30-no ""
    (veg-30 нет)
    (not (rec ?)) =>
    (assert (rec "Груша горгондзола 30см (толстое с сыром)")))

;;; Ветка для пиццы 35-40см
(defrule dough-thin-40-no ""
    (dough-thin-40 нет)
    (not (rec ?)) =>
    (assert (seafood-40 (yesno "Любите морепродукты? (да/нет) - "))))

(defrule dough-thin-40-yes ""
    (dough-thin-40 да)
    (not (rec ?)) =>
    (assert (meat-40 (yesno "Любите мясные начинки? (да/нет) - "))))

(defrule seafood-40-yes ""
    (seafood-40 да)
    (not (rec ?)) =>
    (assert (rec "Том ям с креветками 35-40см (толстое с сыром)")))

(defrule seafood-40-no ""
    (seafood-40 нет)
    (not (rec ?)) =>
    (assert (rec "С лососем и рукколой 35-40см (толстое с сыром)")))

(defrule meat-40-yes ""
    (meat-40 да)
    (not (rec ?)) =>
    (assert (spicy-40 (yesno "Любите острое? (да/нет) - "))))

(defrule meat-40-no ""
    (meat-40 нет)
    (not (rec ?)) =>
    (assert (veg-40 (yesno "Вегетарианская? (да/нет) - "))))

(defrule spicy-40-yes ""
    (spicy-40 да)
    (not (rec ?)) =>
    (assert (rec "Биф хот чили пепперони 35-40см (толстое с сыром)")))

(defrule spicy-40-no ""
    (spicy-40 нет)
    (not (rec ?)) =>
    (assert (rec "Мясная с грибами 35-40см (толстое с сыром)")))

(defrule veg-40-yes ""
    (veg-40 да)
    (not (rec ?)) =>
    (assert (rec "4 сыра 35-40см (толстое с сыром) вегетарианская")))

(defrule veg-40-no ""
    (veg-40 нет)
    (not (rec ?)) =>
    (assert (rec "Маргарита 35-40см (толстое с сыром) вегетарианская")))

