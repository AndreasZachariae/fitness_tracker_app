Version 0.10.0 (Meilenstein M9 immernoch alpha version)
STATUS: FINISHED
    - Im Statistik tab, Kleines info icon rechtsbündig daneben das man antippen kann für die speziellen berechneten metriken wie 1RM. Kurze erklärung wie es berechnet wird und was es aussagt. Das selbe zu Volumen, ist das das gesamte gehobene gewicht? Was ist der Kraftindex?
    - Beim erstellen einer neuen Übung gibt es eine checkbox zum hinzufügen zum Kraftindex. auch dort sollte ein kleines info sysmbol sein das mir mehr imfos dazu gibt. ALso eine kleine erklärung, dass bei aktivieren diese übung mit in den durschnitt zur berechnung des Kraftindex aufgenommen wird. Was passiert wenn ich die Übung iweder deaktiviere? Wird dann der Kraftindex verlauf neu berechnet? Oder bleibt der alte wert bestehen? Wahrscheinlich amcht es sinn wenn man die Übung wieder deaktiviert, dass der Kraftindex neu berechnet wird. Also die Übung wird aus dem Durchschnitt rausgenommen und der Kraftindex wird neu berechnet.
    - Kleine Verbesserung: In der Übersicht des Trainingsplans gibt es oben die Reiter der einzelnen Trainingspläne. Aktuell wird der gerade ausgewählte gehighlighted mit einer grauen box und einem Haken daneben. Der haken erinnert aber sehr an menüs in denen ich zB suchfilter einstelle und auch mehrere auswählen könnte. Hier kann aber ja immer nur einer ausgewählt sein. Evtl den Haken ganz weglassen dann ändert sich auch nicht die größe der Box. Evtl nur die Box highlighten, Gerne auch etwas deutlicher hervorheben evtl mit Farbe. Außerdem läuft die animation irgendwie stockend wenn ich auf einen anderen plan tippe wird laggy ausgegraut und eingegraut. Evtl die Animation etwas flüssiger machen.
    - Bei manchen Übungen wird der Wert bei "Veränderung" schlecht umgebrochen. Wenn dort eine zweistellige zahl mit Komma steht passt der Prozentwert nicht mehr in die selbe Zeile. Evtl immer den Prozentwerrt komplett umbrechen.
    - Supersets von Übungen. Die möglichkeit in der übersicht des trainingsplans zwei Übungen zu einem Superset zusammenzufassen. Also z.B. Bankdrücken und Klimmzüge. Es könnte zB ganz am Ende der Liste eine Option geben "Superset erstellen" (Unter der aktuellen Option + Übung hinzufügen) und dann kann man zwei oder mehr Übungen auswählen. Dann werden diese Übungen in der Übersicht zusammen angezeigt. Also sie bekommen einen Rahmen und der ganze superset wird im Trainingsplan nur zusammen verschoben. Ich kann aber auch die Reihenfolge der Übungen innerhaklb des supersets verändern. Also z.B. Klimmzüge und Bankdrücken tauschen. Nutze ein einduetiges symbol und farbschema für supersets. ALso zB in orange/rot (farbton passend zu den anderen farben der app), das heißt der buttom zum hinzufügen hat diese farbe, dann das als gruppe angezeigte superset hat oben das symbol und die bezeichnung superset und ist evlt schattiert mit einer varianter der farbe. Entsprechend muss die logik des Ablaufs einer session mit pausenzeiten usw natürlich mit supersets klarkommen und diese korrekt zählen. Also zB wenn ich ein superset habe mit 2 Übungen, dann wird die pause zwischen den beiden Übungen nicht gezählt, sondern erst nach dem letzten Satz des supersets. Also zB Bankdrücken 3 Sätze, Klimmzüge 3 Sätze, dann Pause. Also die Pause wird erst nach dem letzten Satz des Supersets gezählt. Evtl auch die Möglichkeit das man die Pausenzeit für das Superset individuell einstellen kann. Also zB 60 Sekunden Pause nach dem Superset.
    - Ähnlich wie die Supersets soll es auch die Option geben Rotationen von übungen innerhalb eines trainingsplans zu erstellen. ALso zB an einem tag mache ich bizeos curls mit Hanteln und am nächsten Tag mache ich bizeps curls mit Seilzuge. Also die Möglichkeit eine Rotation zu erstellen, dass an einem Tag Übung A gemacht wird und am nächsten Tag Übung B. Auch hier sollte es ein eindeutiges Symbol und Farbschema geben, um Rotationen von normalen Übungen zu unterscheiden. Ich denke an einen grünton. Das feld zum erstellen der rotation soll auch am ende der Liste sein, unter der Option "Rotation erstellen". Dann kann man zwei oder mehr Übungen auswählen und diese werden in der Übersicht zusammen angezeigt. Der Trainingsplan wird dann so angepasst, dass an einem Tag Übung A und am nächsten Tag Übung B gemacht wird. Die Logik des Ablaufs einer Session muss auch hier entsprechend angepasst werden, sodass die Übungen korrekt gezählt und angezeigt werden. Beide Übungen werden in einem Rahmen zusammen angezeigt und eine Davon ist die aktive Übung für den aktuellen Tag. DIe andere ist ausgegraut und wird bei der nächsten session aktiv. Evtl auch die Möglichkeit das man die Rotation individuell einstellen kann, also zB 2 Tage Übung A und dann 2 Tage Übung B. Also zB 2 Tage Bizeps Curls mit Hanteln und dann 2 Tage Bizeps Curls mit Seilzug. Die Rotation kann auch beliebig erweitert werden, also zB 3 Übungen in einer Rotation. 
Version 1.0.0 (Meilenstein M10)
STATUS: FINISHED
    - Wie definiert im SPEC.md
    - Initiale library von Übungen. Erstelle eine Liste von Übungen die schon vorher eingerichtet sind ohne, dass man jede übung einzeln erstellen muss. Erstelle alle klassischen Übungen die man im Fitnessstudio an geräten machen kann. Erstelle auch einige Übungen mit Eigengewicht und Zeitübungen wie Plank usw. Orne in die korrekten Kategorien ein.
Version 1.0.1 (Bugfixes nach dem Handytest der 1.0.0, erste veröffentlichte Version)
STATUS: FINISHED
    - Im folgenden kommen die Ergebnisse oder ANmerkungen aus der Testliste für alles test aus der Progress.md die direkt am handy durchgeführt wurden.
    - Das ändern der systemschriftgröße funktioneirt ohne problem. Ist aber ein use case der wahrschienlich nie angewendet wird. Also braucht in der zukunft kein großer fokus drauf gelegt werden
    - Das Hochformat bleibt ist korrekt. ABer ich hatte einmal den eindruck, dass nach dem verwenden der app der automatische drehmodus meines handy eingeschaltet war obwohl der normalerweise immer aus ist. Eventuell hat das verhindern des drehens diese einstellung falsch zurückgelassen.
    - DIe bestätigungshinweise wie "Training verworfen." oder "Satz erfasst" sind nicht notwendig. Einerseits stehen sie zu lange da und versperren die sicht auf die app. Man muss sie aktiv wegwischen. Unabhängig davon sind die bestätigungen gar nicht notwendig da ich eh davon ausgeh, dass alles richtig funktionert. Bei Satz erfasst ist das Rückgängig machen auch nciht notwendig, da man ja auch nachträglich die sätze bearbeiten kann. Nur beim löschen von Sachen wie Körpergewicht einträge oder vergangene Trainings im Verlauf. Da ist es sinnvoll wenn man den hinweis und den rückgägnig button hat. 
    - "Alle Standardübungen sind schon vorhanden" hat funktioniert
    - Bei +Plan öffnet sic korrekt das Menu um dne Name einzugeben, ABer im Hintergrund erscheint ein gelb schwarzes Band. Das sieht komisch aus, kann man komplett weglassen
    - Beim verschieben von Supersets und Rotationen im gesamten Plan sind ein paar Problemen aufgetaucht. Es ist schwer das SUperset eine einzelne Übung nach oben zwischen zwei andere Übungen zu scheiben. Es gibt gefühlt nur einen sehr kleinen Breich in dem man zwischen die beiden Übungen davor kommt. Es geht sehr schnell, dass man dann beide erwischt und ganz nach oben schiebt. Es wäre besser wenn man sobald man mit dem schiebe handle an dem handle der übung vorbeikommt schon direkt die andere übung nach unten snapt und man direkt zwischen den gewünschten übungen einsortiert. Manchmal geht es aber auch schon so. Das ist etwas inkonsistent.
    - Beim Superset ist oben klein die info "Pause nach jeder Runde wie letzte Übung" Das ist etwas zu lang und bricht in die nächste Zeile um. Ich hätte es gerne in einer Zeile zB nur "Pause wie bei letzter Übung". Genauso das Menu zum einstellen kann auch heißen "Pause einstellen" statt Pause anch jeder Runde. Der Titel des popupds kann aber weiterhin "Pause anch jeder Runde" sein. statt aber unter Pause beim standardwert den text "Pause nach jeder Runde wie letzte Übung" reicht auch einfach wie bei letzter Übung". Wenn man dann etwas anderes einstellt verschwindet der Text und die größe des popups ändert sich. Es wäre schöner wenn die größe fix bleibt. evtl passiert das eh durch den kleienren text.
    - Bei der Rotation ähnlich. In dem Popup zu "Wechsel Training nach ... Trainings" ist das popup ungewöhnlich lang gezogen. Es könnte viel kürzer sein und es reicht wenn man das Zähler feld und daneben ANzahl trainings oder so stehen hat. statt den eingestellten wert nochmal in den text zu übernehmen.
    - Vibration bei Pause vorbei funktionerit in der app abe rnur wenn die app aktiv ist. Wenn man in einer anderen App ist kommt keine Vibration. Auch nicht wenn man das display sperrt. Das wäre aber sinnvoll.
    - Der letzte Pausentimer läuft im hintergrund weiter wenn man auf Beenden klickt und noch im beenden übersichtsseite ist. Da kam bei mir dann die Vibration zu Pause vorbei.
    - AUf der Beenden Übersicht muss nicht der Backup hinweis sein. Das ist eher iritierend. Es reicht wenn diese selbe Gelbe Box bei noch nicht erledigtem Backup in den settings Bei Daten auftaucht. Evtl gibt es in Zukunft notifications, dann kann dort eine Backup erinnerung kommen.
    - Der default wert für Backup erinnerungen kann in den settings auch 1 Monat sein.
    - Im Statistik Menü braucht es nicht den toggle um Körpergewicht einzubelenden. Blende die Grafik einfach immer ein.
    - Bei Statistik. Schiebe als zweites direkt nach Kraftindex. Hebe die Serien in Folge besser hervor. Sobald man es einmal nicht macht hat man keine aktive Streak mehr. Es kann aber auch die längste streak angezeigt werden. ABer gekennzeichnet, dass sie nicht aktiv ist.
    - Körper oder gewichte eintragen mit Komma oder mit Punkt ist egal, wird beides akzeptiert, Anzeigen immer mit Komma.
    - Das waren alle Tests zum überpüfen am Hady aus der finalen Testliste und version 1.0.0. Alle vorherigen haben auch erfolgreich funktioniert. Damit kann die Version abgeschlossen werden.
Version 1.1.0 (Gewichtseinstellungen)
STATUS: FINISHED
    - Aktuell ist in der app eine gewichtssteigerung in kg schritten angegeben. Das kann pro app eingestellt werden. Ich möchte zusätzlich in den Einstellung bei Training einen Punkt um die standard gewichtssteigerung festzulegen. in unserem fitnessstudio ist das nämlich an fast alle geräten gleich. 
    - Allerdings nutzen die geräte im studio primär die bounds lbs gewichte. Das heißt auf den gesichten steht beides drauf lbs und kg. Jedes gewicht ist 15 lbs und damit ist auch die steigerung fix. Allerdings werden die kg angaben daneben umgerechnet und dann die kommastelle weggelassen. SO dass manchmal die steigerung 7kg und manchmal 6kg ist. Das ist schwierig in der app abzubilden. Ich möchte aber auf jeden fall, dass die anzeigen in der app überall immer auf kg ist. das heißt es wäre cool in der einstellung eine standard gewichtssteigerung anzugeben zb 15 und daneben auch umzuschalten zwischen kg und lbs. Im hintergrund wird das dann in kg umgerechnet und komma abgescnitten. Diese steigerung wird dann als vorschläge oder bei + und - in einer übung angewendet. 
    - Außerdem gibt es ganz wenige geräte die von eienr anderen marke sind. In unserem fall konkret die Seilzug maschine für bizpes seilzug und trizeps drücken seilzug (Rudern und latzug ist aber eine normale maschine mit 15lbs schritten). Dort werden die scheiben einfach mit 1-15 gelabelt. Wir haben aber rausgefunden, dass eine scheibe 4,5kg entspricht. Das heißt es wäre gut wenn man beim erstellen der übung oder beim bearbeiten auch drei Optionen angeben kann. Entweder steigerung in kg wie davor besprochen, oder steigerung in int anzahl zB 1-15. Oder steigerung in int aber mit bekannten multiplier. Den kann man dann dort hinterlgen zB 4,5kg pro stufe. Und dann zeigt die übung zB DIe Stufen 10 (45kg) Für die berechnung und den vergleich mit anderen übungen kann dann der kg wert genommen werden. Bei übungen ohne bekannten multiplier ist der vergleich dann leider schwierig.
    - wende die änderungen nachträglich für bestehende übungen an.
Version 1.2.0 (Notifications)
STATUS: FINISHED
    - Im Trainingsplan hinterlegen an welchen Wochentagen dieser trainiert werden soll und jeweils an welcher Uhrzeit. Das soll einstellbar sein beim erstellen oder bearbeiten des Trainingsplans.
    - Offenes Problem wenn es mehrere Trainingspläne gibt welche sind aktiv und werden gerade trainiert? Evlt kann ich andere ausgegraut daneben anzeigen und nur bei einzelnen den Plan aktiv stellen. FÜr diese zählen dann auch die Uhrzeiten. Im Normalfall sollte eigentlich nur ein Plan gleichzeitig akitv sein, wechselnde übungen kann man über rotations lösen. Aber manchmal macht es doch sinn auch einen ffreihantel oder cardio plan aktiv zu haben. Deshalb erlaube mehrere alle anderen sind auch sichtbar aber ausgegraut.
    - Notification am Abend vor dem geplanten Trainingstag. Es erinner tmich daran, dass morgen um X Uhrzeit mein training anstehtnund erinnert mich daran einen Slot im buchungssystemzu buchen. (In Zukunft möchte ich hier auch einen Button zum direkten buchen des slots über die website anbieten.)
    - Notifications eine Stunde vor der geplanten session. Erinnerung, dass das Training ansteht. Hier kann gerne auch eine Motivierende nachricht mit drin sein. und eine witzige oder leicht beleidigende aussage enthalten. Erstelle mehrerr mögliche Motivationssprüche. WIe zB. Keine ausreden du faule Sau in 1h ist training. Oder Nicht nur LLMs möchten trainiert werde, In 1h bist du dran. (Als kontext, wir arbeiten alle in einem Forschungsinstitut für Robotik und KI, das heißt anspieluingen doer Wortwitze, auch gerne auf englisch zu themen wie KI, Software, Hardware oder robotik sind sehr gewünscht)
    - Notification über neue updates der App. Dafür soll regelmäßig die website der releases auf github geckechkt werden [Release GymLog 1.0.1 · AndreasZachariae/fitness_tracker_app](https://github.com/AndreasZachariae/fitness_tracker_app/releases/latest) Dort ist das neueste Update hinterlegt. Vergleiche die app version mit latest und wenn es ein neues update gibt benachrichtige den User und biete einen den latest link an oder direkt die Option zum downloaden der .apk Danach muss der user nur noch selber draufklicken um das update zu installieren. Oder gibt es eine andere sinnvolle lightweight option um updates zu verwalten. Ich kenne die zusätzliche app. Aber ich hätte es gerne direkt in dieser app. Zumindest die notification. Dafür braucht die app auch internetzugangh
    - Customizable notification settings for users to choose what they want to be notified about.
    - Integration with device notification systems for seamless alerts.
    - Welche anderen notifications könnten sinn machen? Schlage mir die besten Optionen vor und stelle sie mir als fragen. Ich entscheide dann ob wir sie integrieren.
Version 1.2.1 (Verbesserungen an 1.2.0, gemeinsames Release)
STATUS: FINISHED
    - In den Einstellungen sind die einzelnen Abschnitte wie Training Benachrichtigungen eher unauffällig und klein. Abschnitte besser trennen, evtl. einzelne Abschnitte als Unterseite auslagern, z. B. alle Notifications.
    - Die URL zur Buchungswebsite vorsorglich in einen eigenen Abschnitt „Automatische Buchung“ (eigene Unterseite), dort kommen später die Buchungsdetails hinein.
    - „Wie lange vorher“ ist fett, inkonsistent mit den anderen Einträgen.
    - Bei „Nach Updates suchen“ die Bemerkung „(einziger Internetzugriff)“ weglassen.
    - Einstellungen/Pläne: Draufklicken und drei Punkte doppeln sich. Beim Draufklicken alle Optionen anbieten (umbenennen, duplizieren, löschen); „Aktiv“ und die Trainingstage voneinander trennen. Dasselbe in der Trainingsübersicht; „Frei“ abschaffen, man muss immer erst einen Trainingsplan erstellen.
    - Einstellungen/Über: neuer Punkt „Nach Updates suchen“ zum Antippen; zeigt, ob ein Update verfügbar ist, mit Button zur Release-Website (Release-Infos lesen, Nutzer entscheidet selbst über den Download).
Version 1.2.2 (DEV-App und Updates über GitHub)
STATUS: FINISHED
    - Die DEV-App über GitHub verteilen, damit zum Testen kein USB/WLAN mehr nötig ist: eine einzige Vorab-Release „dev“ (Releases-Tab bleibt übersichtlich), die bei jedem neuen DEV-Build ersetzt wird.
    - Gebaut und hochgeladen per Skript auf dem PC; alle Secrets (Debug-Schlüssel, GitHub-Zugang) bleiben auf dem PC.
    - Die DEV-Release enthält die Testliste fürs Handy (aus PROGRESS.md) und die Änderungen.
    - Beide Apps (echte und DEV) suchen bei jedem Öffnen nach einem Update. Ist eines da: Benachrichtigung und Info in der App mit mehreren Optionen – Link zu GitHub (herunterladen, Changelog lesen) und ein Knopf, der direkt herunterlädt und installiert (neues Recht nötig).
    - Den Changelog bzw. die Testliste kann man in der App aufklappen.
Version 1.3.0 (Verbesserungen während dem Training)
STATUS: FINISHED
    - Bei Zeitübungen sollte man pro Satz einstellen können ob der zähler hochzählt oder wie ein Countdown runterzählt. Evtl einfach durch einen kleinen Pfeil rechts daneben entweder hoch oder runter umswiztchen. Und damit dann auch eine default Zeit pro Hochzahlen runterzählen oder pro Satz machen die per default angenommen wird
    - Vibrationen deutlich stärker 
    - Timer wird nicht auf dem Sperrbildschirm angezeigt
    - Benachrichtigung auf Sperrbildschirm wenn Pausentimer abgelaufen ist
    - Wenn ich übung abtippen sollte die ganze übung sichtbar aufklappen sein bzw nach oben scrollen damit der Anfang sichtbar ist
Version 1.3.1 (Bug fixes)
STATUS: FINISHED
    - Keine Vibration beim Satz speichern und auch nicht bei neuem Rekord. Nur für den Pausentimer
    - Setze die Vibration von Pausenende auf etwas runter auf 300 300 300 ms bei voller stärke.
    - DIe Benachrichtigung zu Buchung am Abend vorher und auch vor dem Training kom bei der finalen app nicht durch. die dev app hat e smir geschickt aber evtl hatte ich die gerade offen. Schau ob das auch am falschen Kanal liegt.
    - Bei neuem Update nicht sofort den ganzen zupdate Bildschirn anzeigen. DIe Benachrichtigung und der blaue Punkt am Zahnrad reicht aus. Dann kann man selber entscheiden wann man das update durchführt.
    - Im Verlauf der Trainings würde ich gerne genauso wie auf dem Zusammenfassungsbericht nach dem Training die Steigerung in Prozent zum letzten mal sehen. Einfach direkt auf dem chip der session +3 % oder so.
    - In der Statistik das Wochenvolumen sit nciht so aussagekräftig. Nehme stattdessen das Trainingsvolumen. Die TImeline muss auch nicht unbedingt stimmen. Setze die Balken einfach nebeneinander.
Version 1.4.0 (Import von externer App)
STATUS: FINISHED
    - Import von einem erstellten trainingsplan aus einer anderen app
    - Aktuell nur für "FitNotes Gym Workout Log" unterstützt
    - Input ist eine .txt datei in dem format wie in ./docs/export.txt
    - automatisch den typ der übung bestimmen und richtige default anzahl sätze und gewicht sowie bei zeitübungen zeiten eintragen
    - Import in Einstellungen/Pläne einen extra button zum importieren. Dann auf dem handy die datei auswählen und der trainingsplan wird angelegt. Evtl muss dann noch die Tage und Uhrzeit manuell eingetragen werden.
Version 1.X.0 (Automatische Buchung)
STATUS: PLANNED
    - Nutze die öffentliche website um eine Buchung durchzuführen.
    - In den einstellungen unter der Buchungswebsite ein Button zum hinterlegen der Buchungsdaten. Dort muss man Email, Anrede, Vornamen, Nachnamen Mobilnummer hinterlegen.
Version 1.5.0 (Herzfrequenz per Bluetooth)
STATUS: FINISHED
    - Live-Puls während des Trainings von einer Garmin-Uhr (Forerunner 255, epix Pro Gen 2; Venu 4 nur, falls sie per Bluetooth überträgt) über die Funktion „Herzfrequenz übertragen“ – Standard-Bluetooth-Pulsmesser, funktioniert auch mit Brustgurten.
    - Pulsmesser einmal in den Einstellungen suchen und merken; während eines Trainings verbindet GymLog sich automatisch, zeigt den Puls an und speichert den Verlauf.
    - Ø- und Max.-Puls und eine Pulskurve in der Zusammenfassung und im Verlauf.
    - Neue Rechte (vom Menschen freigegeben): Bluetooth suchen (ohne Standort) und verbinden; nur ab Android 12.
Version 1.5.1 (Herzfrequenz Verbesserungen)
STATUS: FINISHED
    - Den Puls nicht oben neben Name und Dauer anzeigen, sondern in der aktiven Übung: rechtsbündig vor dem Drag-Handle, etwas größer; ohne gespeicherten Pulsmesser gar nicht, getrennt grau „–“.
    - Puls je Satz (Ø und Spitze) und je Übung (Ø und Max) speichern und in den Satzzeilen anzeigen.
    - Während des Trainings jeden Pulswert in voller Auflösung zwischenspeichern; am Ende nur Zusammenfassungen speichern (Ø/Max/Min, Verteilung, Kurve mit einem Wert pro Minute) und die Zeitreihe löschen.
    - Zusammenfassung und Verlauf: Kurve, Violinplot des Trainings neben dem Durchschnitt der bisherigen Trainings desselben Plans, Spitzenpuls je Übung.
    - Beim Testen des Pulsmessers anzeigen, ob RR-Intervalle kommen. HRV wird nicht weiter umgesetzt (Annahme: keine oder ungenaue RR-Intervalle).
    - Statistik: Tabs Gesamt | Übung | Rekorde, Start auf Gesamt; Verlauf von Ø- und Max-Trainingspuls (Gesamt) und Spitzenpuls je Übung.
    - CSV-Export nur mit den Zusammenfassungen, keine Zeitreihe.
Version 1.6.0 (Pulsbereiche, Cardio und Auswertungen)
STATUS: FINISHED
    - Im Tab Körper ein Puls-Profil: Maximalpuls (mit Info-i, wo er in der Garmin-Connect-App steht), Geburtsjahr und Geschlecht; daraus die Garmin-Pulsbereiche 1–5 (Prozent des Maximalpulses) mit Garmins Farben. Bewusst „Bereich“, nicht „Zone“: Das klassische Zone-2-Training meint die Intensität unter der ersten Laktatschwelle, die individuell ist.
    - Pulsanzeige in den Bereichsfarben; Zeit in den Bereichen nach dem Training.
    - Aufwärmen/Cardio: Zeitübung mit Pulsziel – ein Bereich (Zeit innerhalb zählt) oder ein bpm-Wert (Zeit bei mindestens diesem Puls zählt) für X Minuten; der Timer zählt nur die Zeit im Ziel, vibriert und zeigt „Ziel erreicht“. Ohne Pulsmesser normaler Countdown. (Kein eigener Übungstyp und keine eigene Kategorie: Dafür müsste die Übungstabelle neu angelegt werden – CLAUDE.md, Regel 4.)
    - Pause nach Puls: Haken je Übung im Übungsformular; die Pause endet, wenn der Puls unter den Grenzwert aus dem Puls-Profil fällt (Vorschlag: Ende Bereich 1 = 60 % des Maximalpulses, frühestens nach 30 s) oder die Pausenzeit abläuft – was zuerst kommt.
    - Warnung bei hohem Puls im Puls-Profil (Vorschlag 95 % des Maximalpulses, abschaltbar): Anzeige rot, Vibration, höchstens alle 2 Minuten.
    - Zusammenfassung und Verlauf: Zeit in Bereichen, Erholungspuls, Kalorien. Statistik → Gesamt: Erholungspuls je Training, Wochenbelastung (Edwards-TRIMP aus Bereichs-Minuten) und Kalorien je Woche. Jeweils mit Info-i zu Berechnung und Aussage.
Version 1.6.1 (Bugfixes und Laktatschwellen-Zonen)
STATUS: FINISHED
    - Das info i für Maximalpuls ist aktuell auf der Puls Profil seite direkt. Es macht mehr sinn direkt beim Feld zum eintragend es max puls. Kann auch im Feld sein damit die formatierung nicht komisch aussieht.
    - Die max puls info in Garmin connect ist unter Mehr/Garmin-Geräte, Uhr anklicken,Benutzerprofil/Herzfrequenz- und Leistungsbereiche/Herzfrequenz (Nimm diesen Weg auf, der andere hat nciht funnktioneriet)
    - Im puls profil eintragen bildschirm öffnet sich sobald ich den max puls eintrage die vorschläge für die anderen grenzen. das verschiebt die formatierung und ist sehr komisch. Nimm hier einfach als standard immer den vroschlag, berechne ihn vorasu und trage ihn direkt ein. Evtl auch mit einem info i dahinter mit der erklärung, dass der vorschlag x% von X ist
    - Das selbe für Pause. nenne den Text um in "Pause endet wenn Puls unter"
    - Die auswahl vom Geschlecht funktioniert nicht, es wird keine Option gehighlighted. Keine Angabe ist komisch linksbündig formatiert. Erlaube auch das speichern wenn kein geburtsjahr und Geschlecht angegeben sind. Lasse dann die berechnung der Kalorien einfach weg. bzw setze dort den hinweis, dass dafür jahr und geschlecht notwendig sind.
    - aktuell schlägt das speichern fehl mit dem fehler:Das hat nicht geklappt...
    - Achtung große Änderung: Ich möchte doch die korrekten Zonen basierend auf der Laktatschwelle verwenden. mein garmin zeigt auf der selben seite neben max HF auch LSHF an. Ich möchte also statt max HF jetzt den LSHF wert in die app eintragen und dann die Bereiche direkt so berechnen, dass es den Zonen entspricht. Garmin gibt diese Zonen auch an als 1: 57-66% 2:67-78%, 3:79-89%, 4:90-100%, 5:101-113% von der LSHF. Damit Garmin das auch genauso übenrimmt kann man es dort auch umstellen von max HF auf LSHF. Gib dazu im i auch eine kurze info. Auf der selben Seite unter /Bereiche kann man oben auf "Basiert auf" klicken ud %LSHF auswählen. Nutze diese Grenzen jetzt auch intern für die Zonen berechnungen. NENNE ALLES VON BEREICHE JETZT DOCH ZONEN. 
    - Jetzt folgen noch sonstige Bugfixes.
    - Wenn ich auf training beenden gehe läuft im hintergrund scheinbar immer noch der pausentimer. jedenfalls vibriert es irgendwann dreimal wenn er abgelaufen sit. evtl muss bei ebeenden auch die benachrichtigugn entfernt werden die dann vibriert und natürlich der timer gestoppt.
    - Die Grafik mit puls verlauf und violinenplot ist icht genauso breit wie die zwei Kacheln sätze und volumen darüber. 
    - Mache bei dem violinenplot auch noch eine markeirung für den max puls und gib ihn an. 
    - Erhohlungspuls ist beim testen -6 bpm kann das sein?ich allerdings auch nicht richtig trainiert. 
    - Generell: Fasse alle info i so prägnand wie möglich. Manchmal scheint der text sehr viel und erschlägt einen über die ganze Seite. zB bei Puls "Puls während des Trainings vom Bluetooth-Pulsmesser, als Dursćhscnitt je Minute seit Beginn. Gespeichert werden nur diese Zusammenfassungen , nciht jeder einzelne Wert." Das kann deutlich kürzer gefasst werden und die info übers speichern ist für den nutzer irrelevant. zB: "Verlauf des Puls seit Beginn des Trainings als Durchschnitt je Minute."
    - Auf der Körper seite soll nicht direkt die ganze Liste der gewichtseinträge angezeigt werden. Evlt erst wenn man irgendwo auf einträge klickt öffnet sich eine extra seite. In Zukunft wird hier auch Körperfettanteil usw getrackt. die infos die eine moderne Fitnesswaage auch mit ausgibt.
    - Buchungswebsite in Einstellungen kleiner button um die eingegebene URL direkt im Browser zu öffnen zum testen
    - Download der apk bleibt manchmal ganz am Ende hängen bei 25mb/25mb. Von releases Seite kein Problem aber aus der App bleibt hängen. Dann kann man icht auf öffnen klicken und installieren.
    - Download Fortschrittsanzeige direkt in der App wie in der vorherigen Zwischenversion nur ohne direktes installieren. Dafür muss die apk noch selber angeklickt werden. Ich möchte aber auch keinen Ordner angeben müssen. Entweder direkt in downloads oder in einem app internen Ordnern. Dabei aber sicherstellen, dass nicht alle alten apks den Speicher voll machen. Immer die alte APKs löschen. Eventuell kann das der selbe Default Backup Ordner sein. Dann muss man dort keinen Ordner mehr auswählen sondern klickt einfach nur auf backup ausführen und bekommt dann die Info wo es liegt oder die Option davor den Pfad zu ändern.
    - Download vond er app auslösen aber app installieren weiter manuell. Die app soll diese berechtigungen nicht haben damit der scan ohne probleme durchläuft.
Version 1.6.2 (Boxplot, Geschlecht, APK installieren)
STATUS: FINISHED
    - Geschlecht auswählen auf der Körper tab Puls Profil seite würde man erwarten, dass die ausgewählte optioin in blau gehighlighted ist. Aktuell bnleibt beides grau. 
    - Der violinen plot sieht komisch aus. weil die kurve alles annährt und teilweise noch kurve da ist obwohl der mx wert weit darunter leigt. Das liegt an der automatischen glättung. Ich glaube ich möchte lieber einfach einen ausführlichen box plot. Heißt mit median, quartilen und whiskers die das max und min anzeigen. Wie bisher dann den verlgiech mit den bisherigen trainings auch dargestellt als so ein boxplot. Gerne kurze i info zum boxplot zu quartilen und min max + ausreißer.
    - Der Dateibrowser der sich öffnet um die apk zu laden lädt nicht direkt den richtigen unterordner GymLog. Das sollte direkt der richtige Ordner sein in dem die apk liegt.
    - Problem: Wenn ich auf die apk klicke kann ich sie nciht installieren weil Files by Google nicht dazu berechtigt ist. Scheinbar ist die app von files by google abgespeichert worden? oder Nur weil ich sie von dort öffnen möchte? Das sollte so wie vorher durch klicken funktionieren.
    - Auch bei der Benachrichtigung zum download der apk die dort kommt steht unbekannte quelle com.android.providers.media
Version 1.6.3 (Bugfixes)
STATUS: FINISHED
    - App fragt nicht nach Geräte in der Nähe Berechtigung. Bei der Dev app geht das dort wird die berechtigung angefragt. aber die finale app fragt gar nicht.
    - Während Garmin auf broadcast heart rate ist kommen die Benachrichtigungen zu Pause vorbei nicht mehr auf der Uhr an. Aber es kann sein, dass es dafür keine lösung gibt und die notifications während der broadcast app einfach stumm sind.
    - Rekorde nicht pro Satz sondern für die ganze Übung zB über gesamtes Volumen der übung. Der Rekord soll motivieren sich zu steigern und aber auch bei den letzten sätzen noch alles geben.
    - Vorschläge sind nicht eindeutig. Was ist die Regel für den Vorschlag? Meine Idee ist zB wenn man das letzte mal alle sätze mit der selben Wiederholung und Gewicht geschafft hat sollte man eins aufsteigen. Gib mir dazu ein paar Vorschläge 
    - Slider für stärke der Vibration in Einstellungen Training. Evtl gar kein toggle sondern wenn Slider 0 ist aus. Beim slider loslassen einen kurzen test in der stärke nur ein Puls ausgeben.
Version 1.7.0 (Mehr Körperdaten)
STATUS: FINISHED
    - Neben dem Gewicht möchte ich auch bei Körper weitere Daten tracken die mir meine smarte waage anzeigt. Aber nicht jeder hat so eine waage deshalb sollte nur das gewicht default sein. Aber auf einem button in de rnähe soll man auhc die anderen Daten eingeben können. So kann man auch bei dem graph als verlauf oben switchen welche daten man sich anzeigen möchte ähnlich wie bei dem statistik screen. Ich möchte die Daten: Muskekmasse anteil, Körperfettanteil, Körperwasseranteil, Knochenmasse
    - Übungsanzeige während dem Training neu designen. Das Handy steht in einer Halterung direkt am Trainingsgerät bei dem dann unten Zwei-drei Zentimeter verdeckt sind. Genau die Pause und der Button zum Speichern des Satzes. Die anderen Sachen sind während dem Training nicht so wichtig wie ganz unten die tabs wie Statistiken und Köper oder der zusätzliche Satz usw. Aber die Pause könnte zB ganz oben unter dem Timer sein. Der Satz speichenr Knopf könnte weiter oben im Übungs chip sein. DIe anderen buttons wie +1 Satz oder Übung beenden sind nicht so wichtig und könnten unten bleiben. Belasse die bisherige ansicht genauso wie sie war. FÜge die neue umgestaltete Version zusätzlich hinzu. Füge in den Einstellungen unter Training eine Option hinzu um die Übungsansicht umzuschalten zwischen diesen beiden Optionen. STandard und "Optimiert für Traininsgerätehalterung"
Version 1.7.1 (Bugfixes)
STATUS: FINISHED
    - Statt Beim Update "Ordner GymLog öffnen" sowas wie "Zur .apk"
    - Beim eintragen der weiteren Werte zB Körperfett kommt die tastatur hoch, das ist richtig, aber es kommt auch eine graues panel noch höher, dass alles etwas nach oben verschiebt und den großteil des bildschirms verdeckt. Please fix
Version 1.8.0 (Feedback über Google-Formular, Vorschlag von Claude)
STATUS: FINISHED
    - Ziel: Nutzer melden Bugs und wünschen Funktionen direkt aus der App, ohne GitHub-Konto. Nichts geht automatisch in die Entwicklung: Claude bereitet die Meldungen mit Optionen auf, der Mensch entscheidet je Punkt, erst dann kommt er auf die Roadmap.
    - Grundsätze: Die App selbst geht dafür nicht ins Netz (der Browser sendet, CLAUDE.md Regel 6 bleibt unverändert). Kein Token, keine Secrets in der App. Rohdaten der Nutzer werden nie committet (das Repo ist öffentlich).
    - Teil 1 – Google-Formular (einmalig, der Mensch in seinem Google-Konto):
        - Felder: „Art“ (Auswahl: Bug / Funktionswunsch), „Beschreibung“ (Absatz, Pflicht), „App-Version“ (Kurzantwort, z. B. 1.8.0 oder 1.8.0-dev.70), „Kanal“ (Release / DEV), „Android-Version“ (Kurzantwort, optional).
        - Einstellungen: keine Anmeldung nötig, keine E-Mail-Adressen erfassen, mehrere Antworten erlaubt.
        - Antworten in eine Google-Tabelle; dort „Im Web veröffentlichen“ → nur das Antwortblatt als CSV. Das ergibt eine feste Adresse, die immer den aktuellen Stand liefert.
        - Für die App: die Formular-ID und die „entry.…“-Nummern der Felder aus „Vorausgefüllten Link abrufen“. Die sind nicht geheim (das Formular ist ohnehin öffentlich).
        - Stand 15.11.2026: Formular „GymLog Feedback“ angelegt (öffentlich, ohne Anmeldung erreichbar): https://docs.google.com/forms/d/e/1FAIpQLSd82s3DDN66toHKX6fiwdhDY5c5QiDEOJ_1_qZXbwxTKEz95g/viewform Die Tabelle ist angelegt; ihr Link steht absichtlich nicht hier (siehe CSV-Adresse).
        - Felder (ausgelesen 15.11.2026): Art `entry.174375934` (Bug / Funktionswunsch), Beschreibung `entry.436842667`, App-Version `entry.236193311`, Kanal `entry.2091464426` (Release / DEV), Android-Version `entry.943036014` (optional). Vorausgefüllter Link: `…/viewform?usp=pp_url&entry.…=…` (Werte URL-kodiert, Auswahl exakt wie die Option geschrieben).
        - Probelauf 15.11.2026 (Claude: vorausgefüllter Link, zwei als TEST markierte Antworten, CSV abgeholt und verarbeitet): Zeitstempel, Art, Beschreibung (Umlaute, Anführungszeichen, Zeilenumbruch), Version und Kanal kommen exakt an. Android-Version kam zuerst leer an (doppelte Spalte in der ersten Tabelle); mit der neuen Tabelle (15.11.2026, Adresse in `.local/feedback-csv-url`) kommen alle sechs Spalten richtig an.
        - Die CSV-Adresse ist halb geheim (wer sie kennt, liest alle Antworten): Sie liegt in `.local/feedback-csv-url` im Projekt (in `.gitignore`, also nie im öffentlichen Repo; der Container darf sie lesen – Entscheidung des Menschen, 15.11.2026). Nicht in `.secrets/` (Regel 3, dort liegt der Keystore). Eingerichtet und geprüft: Export als CSV ohne Anmeldung.
    - Wunsch des Menschen (15.11.2026): Feedback direkt in der App in ein Textfeld schreiben und absenden, ohne das Google-Formular zu sehen. Technisch geht das: Die App schickt dieselben Felder per HTTPS-POST an `…/formResponse` (im Probelauf mit curl erprobt; Antwort 200 und Seite „Ihre Antwort wurde gesendet“). Voraussetzungen und Folgen:
        - CLAUDE.md Regel 6 muss erweitert werden: INTERNET zusätzlich für das Absenden des Feedbacks an `docs.google.com` (nur nach Tippen auf „Senden“). Ausdrückliche Freigabe des Menschen bei der Umsetzung nötig; Architekturtest um diese eine Adresse erweitern.
        - Erfolg prüfen: Statuscode 200 und Bestätigungstext; sonst „Hat nicht geklappt – erneut versuchen“, der Text bleibt erhalten. Offline: Entwurf bleibt gespeichert, Senden später erneut (kein automatisches Hintergrund-Senden).
        - Risiko: Google kann das Verhalten von `formResponse` ändern (inoffizieller Weg). Rückfallebene: Knopf „Im Browser öffnen“ mit dem vorausgefüllten Link.
        - Kein Token, keine Anmeldung, kein Geheimnis in der App (Formular und Feldnummern sind öffentlich).
    - Vereinfachung (Vorschlag, 15.11.2026): Die App braucht kein eigenes Textfeld. Zwei Knöpfe „Bug melden“ / „Funktion wünschen“ öffnen das Formular mit vorausgefüllter Art, App-Version, Kanal und Android-Version; die Beschreibung tippt der Nutzer direkt im Formular. Vorteile: keine Längengrenze der Adresse, kein Entwurf in der App, weniger Code. Nachteil: Schreiben im Browser statt in der App. Bei der Umsetzung nicht gewählt: Der Mensch wollte das Textfeld in der App und das Senden ohne Formular (siehe oben).
    - Teil 2 – In der App: Einstellungen → Über → „Feedback geben“:
        - Eigene Seite: Auswahl Bug / Funktionswunsch (SegmentedButton), mehrzeiliges Textfeld (höchstens ca. 1.500 Zeichen, weil die Adresse eine Längengrenze hat), kurzer Hinweis „Bitte keine persönlichen Daten“.
        - Version, Kanal (DEV/Release) und Android-Version werden automatisch eingetragen und vor dem Absenden angezeigt; ein Schalter erlaubt, Version und Android-Version wegzulassen.
        - „Im Browser absenden“ öffnet den vorausgefüllten Formular-Link (`…/viewform?usp=pp_url&entry.…=…`); der Nutzer prüft und tippt dort auf „Senden“. Ohne Netz sagt der Browser das selbst.
        - Der Entwurf bleibt lokal gespeichert, bis abgesendet wurde (z. B. beim Zurückkehren aus dem Browser fragen „Abgesendet? Entwurf löschen“).
        - Technisch: nur `url_launcher` (schon vorhanden, `https`-VIEW steht im Manifest). Keine neue Berechtigung, keine neue Abhängigkeit, keine Datenbank-Migration (Entwurf in den Einstellungen oder als Datei).
        - Tests: Link-Aufbau (Kodierung, Umlaute, Zeilenumbrüche, Kürzen bei Überlänge) als reines Dart; Widget-Test der Seite; Architekturtest „App spricht weiterhin nur GitHub an“.
    - Teil 3 – Abholen: `scripts/feedback-pull.sh` (im Container; Claude darf es ausführen, es spricht nur Google an, nicht GitHub):
        - Liest die Adresse aus `.local/feedback-csv-url`, lädt die CSV mit curl nach `docs/feedback/inbox.csv`.
        - Merkt sich den Zeitstempel der letzten verarbeiteten Antwort (`docs/feedback/last-processed.txt`) und meldet „N neue Meldungen“.
        - `docs/feedback/` steht in `.gitignore`: Die Rohtexte der Nutzer verlassen den Rechner nicht.
    - Teil 4 – Aufbereitung durch Claude (auf „Werte das Feedback aus“):
        - Liest nur die neuen Zeilen aus `docs/feedback/inbox.csv`, fasst Doppeltes zusammen, verwirft Leeres und Spam.
        - Schreibt `docs/feedback/FEEDBACK.md` (ebenfalls nicht committet). Je Punkt: Nummer und Datum, Art, Kurzfassung in eigenen Worten (ohne persönliche Angaben), betroffene Version, Einschätzung (machbar / nur teilweise / nicht machbar – mit Grund, z. B. „bräuchte eine neue Berechtigung, Regel 6“).
        - Dazu zwei bis drei Umsetzungsoptionen, die sich in Umfang und Funktionen unterscheiden, z. B. A = kleinste Lösung, B = empfohlen, C = ausgebaut. Je Option: was sich für den Nutzer ändert, welche Bereiche im Code, ob Datenbank-Migration oder Backup-Format betroffen sind, neue Berechtigungen/Pakete, Aufwand (S/M/L), Risiken.
        - Am Ende jedes Punkts ein Entscheidungsfeld: „[ ] A  [ ] B  [ ] C  [ ] nicht umsetzen  – Anmerkung: …“.
    - Teil 5 – Entscheidung und Roadmap:
        - Der Mensch kreuzt je Punkt an (in der Datei oder im Chat) und ergänzt bei Bedarf.
        - Claude legt daraus eine neue Version in `docs/ROADMAP.md` an (STATUS: PLANNED), mit der gewählten Ausprägung je Punkt in eigenen Worten, und vermerkt in `FEEDBACK.md`, was übernommen bzw. abgelehnt wurde.
        - Umsetzung erst nach „Setze Version X um“, wie bisher (Plan, Tests, Testliste, CHANGELOG, Stopp). Im CHANGELOG optional „Danke für eure Meldungen“.
        - Optional: In der Google-Tabelle eine Spalte „Status“ (neu / übernommen in 1.9.0 / abgelehnt) zum eigenen Überblick; das Skript liest sie nicht.
    - Erweiterungen für später (nicht Teil dieser Version): Benachrichtigung per E-Mail bei neuen Antworten (Google Forms bietet das an); direktes Senden aus der App ohne Browser (bräuchte Netzzugriff auf Google, Regel 6 – nur mit Freigabe); Screenshot anhängen (Google Forms erlaubt Datei-Uploads nur mit Google-Anmeldung, daher eher nicht).
    - Offene Entscheidungen vor der Umsetzung: Ort der Seite (Über oder eigener Eintrag in den Einstellungen)? Soll es das auch in der echten App geben oder nur in der DEV-App? Version/Android immer mitsenden oder nur mit Schalter? Text der Hinweise.
Version 1.8.1 (Bugfixes)
STATUS: FINISHED
    - Ich habe in docs ein foto abgelegt von den realen scheiben am gerät. Es gibt in der aktullen implementierung immernoch ein problem, dass zB 39 angenommen wird obwohl auf dem gerät 38 kg steht. Bitte versuche nochmal eine regel für die umrechnung von lbs zu kg zu finden. Wenn es keine regel gibt. Dann nimm diese werte aus dem foto fest an.
    - Mache im Körper tab auch bei den anderen graphen wie körperfett usw eine 7 tage durschnitt linie wie bei Gewicht.
    - Die notifiation 1 h vor training. Mehr unterschiedliche Sprüche. Nacheinander, nicht random weil es kommt immer nur das selbe.
Version 2.0.0 (Roboter-Tab und neuer Name body.fit())
STATUS: FINISHED
    - Konzept und Spezifikation: `docs/ROBOTER.md` (verbindlich für 2.0). Umsetzung in 7 Etappen, jede mit DEV-App, Commit und Stopp; die echte App bekommt 2.0.0 erst nach der letzten Etappe.
    - Nach sieben Handytests mit der DEV-App weicht die fertige 2.0.0 in vielem von den Entscheidungen unten ab (Akku mit vier Vierteln statt Notstrom, Stärke 1–3 = Grafikstufe, Überhitzung je Aktionsart, Initiative aus Cardio statt Tempo, keine Sprechblasen, Herausforderer, Kampflog, Erweiterungen, Kategorie Cardio, DEV-App „body.dev()“, Roboter als Bild teilen, Startbildschirm-Widgets). Maßgeblich ist `docs/ROBOTER.md`, die Annahmen stehen in `docs/PROGRESS.md`.
    - Wunsch (05.12.2026, eigene Worte): Der zweite Tab wird statt „Verlauf“ ein Roboter-Tab mit kleinem Roboter-Symbol (das Wort „Tamagotchi“ kommt nicht vor). Der Verlauf wandert als vierter Reiter in die Statistik (Gesamt, Übung, Rekorde, Verlauf).
    - Ein kleiner Pixel-Art-Roboter trainiert mit: Wer Beine trainiert, bekommt einen Roboter mit kräftigeren Beinen. Ohne Training „verhungert“ er; die Serie hält ihn am Leben. In der Mitte steht der Roboter wie der Vault Boy in Fallout, außen herum die Körperregionen mit Prozentwert. Je Region 3 Grafikstufen (Grundzustand, stabil, massiv), mechanische Aktuatoren statt Muskeln.
    - Zusatzwerte wie Präzision aus der Serie, Tempo aus schnellem Training mit vielen Übungen, Ausdauer; Rekorde geben Skillpunkte für freischaltbare Fähigkeiten. Fair für alle: Wer schon drei Monate trainiert, darf nicht automatisch viel stärker sein.
    - Kampf wie bei Pokémon, aber asynchron: Jeder stellt ein Programm aus 5 Aktionen ein (je Muskelgruppe genau eine Attacke, z. B. Tornado-Kick für Beine, plus freigeschaltete Module), die Stärke folgt der Verteilung des Trainings, eine Trefferchance entscheidet über Treffer. Gegner per NFC (Handys aneinander) oder QR-Code laden, Kampf ansehen. Start mit 10 Leben.
    - Rest der App bleibt frei von dem neuen Feature.
    - Entscheidungen (05.12.2026): Notstrom statt Tod (2 Trainings laden wieder auf); Regionsanteile aus den letzten 7 Tagen; Balance nur über Überhitzung (dieselbe Aktion hintereinander −1); 1 Skillpunkt je Übungs-Rekord, wenn die Übung schon in mindestens 3 früheren Trainings vorkam; Punkte nur für Module; Zusatzwerte Präzision, Tempo, Ausdauer, Glück; Grafikstufen „Serie + Drittel“; Austausch per NFC + QR + Text-Code; Extras Übungsgegner, Kampf-Tagebuch, Sprechblasen, Lackierungen; 10 Leben, Grundschaden 1–4.
    - Aus „Personality“ übernommen: Neues Icon – ein kleiner Roboter, derselbe wie der Grundroboter im Roboter-Tab. Ein Icon, das sich mit der Serie oder bei drohendem Serienverlust ändert, kommt erst nach 2.0 (siehe `docs/ROBOTER.md` §13).
    - Neuer Name: GymLog ist zu generisch, etwas Technisches wie body.train(). Entscheidung: **body.fit()** (DEV-App „body.dev()“). Paket `de.gymlog.app`, Datenbank, Backup-Kennung und Dateinamen bleiben.
    - Die Erinnerungen sind schon Roboter- und KI-themed; die Sprechblasen des Roboters übernehmen diesen Ton.
    - Vor Etappe 6 (NFC und QR-Scanner) braucht es die ausdrückliche Freigabe des Menschen für eine Erweiterung von CLAUDE.md Regel 6 (Berechtigung NFC; Code-Scanner der Google-Play-Dienste ohne Kamera-Recht).

Version 2.1.0 (Roboter: Balancing und übersichtliche Kämpfen-Seite)
STATUS: FINISHED
    - Wunsch (07.12.2026, eigene Worte): Wer starke Beine hat, setzt heute nur noch die Bein-Attacke ein. Künftig fix 6 Plätze, jeder Körperbereich genau einmal; die aktiven Module über einen Tausch. Kampf immer bis zum K.O., das Programm läuft in Schleife.
    - Entscheidungen (07.12.2026): Variante „6 Plätze + Tausch“ – ein Hotswap für alle, neues Upgrade „Hotswap“ bis zweimal kaufbar (max. 3 getauschte Attacken), ersetzt die Speichererweiterung; nie mehr als 6 Plätze, auch in allen Mini-Ansichten; getauschte Module wie die passiven hervorgehoben. Überhitzung entfällt. Stufen dynamisch nach Rang: die zwei größten Anteile 3, die mittleren 2, die zwei kleinsten 1, 0 % gibt 0.
    - Akku: −10 % statt −15 % Präzision je fehlendem Viertel, erst ab ½ (eine Woche ohne Training ohne Malus).
    - Fehler: Leben (und Glück, Cardio) kamen bei eingefrorenem Fenster aus den Trainings vor Wochen statt aus den echten letzten 7 Tagen.
    - Kämpfen-Seite auf einen Bildschirm: Bilanz in eigener Box, ein Knopf „Gegen Freunde“ (QR-Code, daneben Scannen/NFC, darunter Code-Feld mit Löschen und „Kämpfen“, keine Anleitung), Übungsgegner in einem Blatt. Vor Freundeskämpfen eine Vorschau des Gegners mit „Programm anpassen“ und „Kämpfen“.
    - Robotercode `BF7`: Kämpfe gegen Handys mit 2.0.0 gehen erst, wenn beide aktualisiert haben.
    - Nach dem 14. Handytest (07.12.2026, Entscheidung des Menschen): Hotswap entfällt ganz. Passive Module heißen „Upgrades“ (dazu die Reparaturdrohne: einmal unter 50 % Leben +3, und die Speichererweiterung, früher Modulerweiterung); Energieschild, Überladung und Zielerfassung werden Kampfmodule zum selben Preis; Ranziehen, Wegdrücken und Glückstreffer entfallen. Shop mit zwei Reitern, Kampfprogramm auf einer Seite, QR-Code und NFC wieder eigene Seiten. Robotercode `BF9`.
    - Nach dem 15. Handytest (08.12.2026, Entscheidung des Menschen): Nach dem Münzwurf passt niemand mehr sein Programm an, NFC mit nur einer Berührung; Initiative bleibt Zufall (50 % + Unterschied), aber klarer angezeigt. Kampflog mit Filter „Freunde“, kompakte Einträge; Upgrade-Auswahl wie die Kampfmodule; Shop mit Punkten oben und Reitern wie Karteikarten; Herausforderer als gelbe „1“ hinter „Kämpfen“.

Version 2.1.1 (Roboter: Bugfixes und Balancing)
STATUS: FINISHED
    - Wunsch (08.12.2026, eigene Worte): Leben bei Akku 2/4 schien nicht abgezogen; „eingerostet“ in der Akku-Tabelle raus; Präzise darf auf 0 senken; Texte zu Panzerplatten, Durchschlag, Korrosion klarer; Zielsensor +15 %; Überladung −2 Leben, −10 % Präzision, 3 Punkte; Upgrades und Kampfmodule nach Preis sortiert; Reiter im Shop ohne grauen Kasten, gekaufte Module abgegrenzt; kein Shop-Knopf im Upgrade-Steckplatz, Hinweis stattdessen; Initiative als Anteil an der Summe beider.
    - Wunsch (09.12.2026, allgemein): „Zum Ordner“ beim Update öffnet auf manchen Handys nichts – Ausweichen auf Files by Google usw.; Backup-Import startet im Backup-Ordner; Backup-Erinnerung weg, stattdessen automatisches Backup alle 2 Wochen; Trainingsansicht unter Darstellung; Schalter für Roboter-Benachrichtigungen; Shop-Liste wieder mit Rahmen.
    - Entscheidungen (09.12.2026): alles in 2.1.1; die 5 neuesten automatischen Backups bleiben.
    - Entscheidungen (08.12.2026): Akku-Abzug immer nach Ladung (auch beim Aufladen; ein Roboter ohne jedes Training ohne Abzug); Energieschild bleibt, kostet aber 3 Punkte.

Version 2.2.0 (body.fit() fürs iPhone als Web-App)
STATUS: FINISHED
    - Wunsch (10.12.2026, eigene Worte): body.fit() soll auch auf dem iPhone laufen, ohne Apple-Entwicklerkonto und App Store. Eine Webseite, die genauso aussieht wie die Android-App; Benachrichtigungen, Widgets und Pulsmesser dürfen fehlen. Auf der Release-Seite soll es zusätzlich etwas für iPhone-Nutzer zum Herunterladen und Benutzen geben.
    - Analyse (10.12.2026): Flutter baut denselben Code als Web-App; Flutter zeichnet jedes Pixel selbst, mit den gebündelten Barlow-Schriften sieht sie gleich aus. Probebau in einer Kopie: `flutter build web` geht ohne Änderung durch (auch der Wasm-Probelauf). Erster Aufruf ca. 4,5 MB (gzip), danach offline. Alternativen (eigene iOS-App mit Apple-Konto für 99 €/Jahr und TestFlight, Sideloading mit Neusignieren alle 7 Tage) verworfen.
    - Entscheidung Auslieferung (Annahme, vor der Umsetzung änderbar): Eine heruntergeladene Datei lässt sich auf dem iPhone nicht als App benutzen (Safari führt aus „Dateien“ kein JavaScript mit dauerhaftem Speicher, keinen Service Worker und kein Wasm aus). Deshalb läuft die Web-App unter einer festen Adresse auf GitHub Pages (`https://andreaszachariae.github.io/fitness_tracker_app/`, DEV unter `…/dev/`). In Safari öffnen → Teilen → „Zum Home-Bildschirm“: Danach startet sie wie eine App mit eigenem Symbol, Vollbild und offline. Auf der Release-Seite steht ein Abschnitt „iPhone“ mit Link und drei Schritten statt einer Datei.
    - Entscheidung Code: **ein Branch, eine Version, ein Changelog** für Android und Web. Unterschiede nur über eine Plattform-Schicht (`PlatformFeatures`-Provider: kann benachrichtigen, vibrieren, Bluetooth, NFC, automatische Backups in einen Ordner, selbst aktualisieren …) und bedingte Imports für `dart:io` bzw. MethodChannels. Die UI fragt nur den Provider, nie `kIsWeb` direkt, damit Widget-Tests beide Varianten prüfen. Zwei Branches würden jede Version doppelt pflegen.
    - Was im Web wie bisher geht: Pläne, Training mit sofort gespeicherten Sätzen, Session-Timer, Verlauf, Statistik, Rekorde, Körper, Roboter (Kämpfe, Shop, Programm, Übungsgegner, Herausforderer, Kampflog), CSV-Export, Backup und Import (dasselbe JSON wie Android, also auch Umzug Android ↔ iPhone), FitNotes-Import.
    - Was im Web fehlt bzw. ersetzt wird: Erinnerungen und alle Benachrichtigungen (iOS kennt im Web nur Push über einen Server); Vibration (Safari kann es nicht) → Ton und Anzeige beim Pausenende, nur bei offener App; Pulsmesser (kein Web-Bluetooth in Safari); NFC und QR-Scanner → QR-Code anzeigen und Text-Code eintippen bzw. teilen; Startbildschirm-Widgets; Update-Abfrage und APK-Download → die Web-App aktualisiert sich selbst; automatisches Backup alle 2 Wochen in einen Ordner → Hinweis „Backup fällig“ mit einem Tipp auf „Sichern“ (Teilen-Menü → „In Dateien sichern“/iCloud).
    - Datensicherheit im Web (gilt wie die harten Regeln): Daten liegen nur im Speicher dieser Web-App auf dem iPhone und hängen an der Adresse. **Adresse, Repo-Name und Pfad nie ändern**, sonst startet die Web-App leer. Löschen des Home-Bildschirm-Symbols löscht die Daten; das steht in der Anleitung und im Backup-Hinweis. Beim Start `navigator.storage.persist()` anfragen. Release und DEV nutzen verschiedene Datenbanknamen (`gymlog` bzw. `gymlog_dev`), weil beide auf derselben Origin liegen. Die Speicherart (OPFS oder IndexedDB) wird beim ersten Start festgelegt und gemerkt und wechselt nie stillschweigend; „Über“ zeigt sie an.
    - Vor Etappe 1 braucht es die ausdrückliche Freigabe des Menschen, CLAUDE.md zu erweitern: Regel 6 (die Web-App wird von GitHub Pages geladen, alle Dateien selbst gehostet, kein CDN, keine nachgeladenen Ersatzschriften, sonst kein Netz außer dem Feedback-Formular), Regel 2 (`release.sh` und `release-dev.sh` auf dem PC veröffentlichen zusätzlich den Branch `gh-pages`) und eine neue Regel „Web-Adresse und Datenbanknamen der Web-App nie ändern“. Einmalig auf GitHub: Pages für den Branch `gh-pages` einschalten (macht der Mensch, steht dann im README).
    - Mindestens iOS 16.4 (Bildschirm anlassen, Web-Apps auf dem Home-Bildschirm). Getestet wird auf dem iPhone des Menschen mit der DEV-Web-App; im Container gibt es kein Safari, Claude prüft nur Bau und Tests.
    - Umsetzung in 4 Etappen, jede mit Plan in `docs/PROGRESS.md`, `./scripts/check.sh` grün, Commit, Testliste fürs iPhone und Stopp. Die Android-App muss nach jeder Etappe unverändert funktionieren (APK bauen, DEV-App kurz prüfen).
    - **Etappe 1 – Grundlage, Datenbank, DEV-Auslieferung (M):** Web-Ziel per `flutter create --platforms=web`; Plattform-Schicht und bedingte Imports für die 5 Dateien mit `dart:io` und die 7 Dateien mit MethodChannels (im Web leere Implementierungen, keine Abstürze). Drift im Web: `sqlite3.wasm` passend zur Version des Pakets `sqlite3`, `drift_worker.js` aus dem Projekt gebaut, beide selbst gehostet. Probe in Safari, ob ein eigener Service Worker die Kopfzeilen COOP/COEP setzen kann (GitHub Pages kann es nicht), damit OPFS geht; sonst IndexedDB und die Lücke beim Speichern in `docs/PROGRESS.md` beschreiben. Speicherart danach endgültig festlegen. `flutter build web --no-web-resources-cdn`, Ersatzschriften (z. B. für Symbole) selbst gehostet. `scripts/build-web.sh [--dev]` → `dist/web/` bzw. `dist/web-dev/`; `check.sh` baut zusätzlich das Web. `release-dev.sh` (Mensch, PC) legt die DEV-Web-App nach `gh-pages:/dev/`. Ziel: In Safari öffnen, Training anlegen, Sätze erfassen, Seite neu laden – alles noch da.
    - **Etappe 2 – App-Hülle und iPhone-Bedienung (M):** `manifest.json` (body.fit() bzw. body.dev(), Vollbild, Hochformat, Farben), Apple-Meta-Tags, Symbol 180 px aus dem Roboter-Icon, Startfarbe ohne weißes Aufblitzen. Service Worker: alle Dateien für offline zwischenspeichern, neue Version erkennen und als Hinweis „Neue Version – neu laden“ anbieten, nie mitten im Training neu laden. Ränder für Notch und Home-Leiste (`viewport-fit=cover`), Zahlentastatur mit Komma, Scrollen und Tastatur, die Felder nicht verdeckt. Jede Seite braucht einen sichtbaren Zurück-Knopf (iOS-Web-Apps haben keine Zurück-Taste). Querformat sauber abfangen (iOS ignoriert die Hochformat-Sperre). Bildschirm bleibt im Training an (`wakelock_plus`).
    - **Etappe 3 – Funktionen ohne Android-Technik (M):** In den Einstellungen nur zeigen, was geht (Erinnerungen, Updates, Pulsmesser, Roboter-Benachrichtigungen, Widgets im Web ausblenden). Pausen-Timer mit Ton (Web-Audio, durch den Tipp auf „Satz erfassen“ freigeschaltet) und Anzeige, gerechnet aus Zeitstempeln, damit er nach dem Wechsel in eine andere App stimmt. Backup: „Backup erstellen“ über das Teilen-Menü mit Datei, Hinweis „Backup fällig“ nach 14 Tagen (ersetzt das automatische Backup), Import und FitNotes-Import über die Dateiauswahl, CSV-Export. Roboter-Austausch: QR-Code anzeigen, Text-Code teilen und eintippen; „Roboter als Bild teilen“ über das Teilen-Menü; NFC und Scanner ausgeblendet. Feedback: Absenden ans Google-Formular aus dem Browser prüfen (CORS bzw. COEP können die Antwort blockieren), sonst vorausgefüllt im Browser öffnen; statt Android-Version die iOS-Version senden.
    - **Etappe 4 – Release-Auslieferung und Texte (S):** `release-build.sh` baut die Web-App mit; `release.sh` (Mensch, PC) veröffentlicht sie nach `gh-pages:/` erst nach dem erfolgreichen Release und lässt `/dev/` stehen. Release-Fußtext `.github/release-footer.md` mit Abschnitt „iPhone“ (Link, Safari → Teilen → „Zum Home-Bildschirm“, Daten bleiben nur bei behaltenem Symbol, Backup regelmäßig); README-Abschnitt für den Menschen (Pages einschalten, Rückweg bei Problemen); CHANGELOG 2.2.0 mit iPhone-Hinweis; „Über“ zeigt im Web die Adresse. Umzug Android → iPhone mit Backup einmal komplett durchspielen.
    - Risiken: OPFS in Safari nur mit Kopfzeilen über den Service Worker (Etappe 1 klärt es); Bedienung von Flutter-Web in Safari (Tastatur, Scrollen) braucht mehrere iPhone-Testrunden; jede künftige Version kostet ca. 10–20 % mehr für die Web-Prüfung.

Version 2.2.1 (Fix: QR-Code scannen)
STATUS: FINISHED
    - Fehler (11.12.2026, Mensch, Release-App 2.2.0 auf Android): „Scannen“ öffnet keine Kamera, beim Tippen passiert nichts.
    - Ursache: Fehler des Google-Code-Scanners (Modul fehlt, Kamera-Recht der Play-Dienste fehlt, Play-Dienste zu alt) kamen als unbehandelte Ausnahme an und wurden still verschluckt. Kein Recht der App fehlt (GymLog braucht für den Scanner absichtlich kein Kamera-Recht).
    - Nachtrag (11.12.2026, Mensch): In der DEV-App ging das Scannen immer, nur in der echten App nicht. Einziger Unterschied im Android-Code: Flutter schrumpft nur den Release-Build mit R8 (wie schon bei Bluetooth 1.6.3 und dem Benachrichtigungs-Symbol 1.3.1). Entscheidung (Annahme, sicherer): Release ohne R8, also derselbe Code wie die getestete DEV-App; ca. 3,5 MB größer.
    - Entscheidung (11.12.2026): Fix als 2.2.1. Das Scanner-Modul wird vorher angefordert; jeder Fehler zeigt eine Meldung mit Grund und Ausweg (Einstellungen, Play Store, Code kopieren und einfügen).

Version 2.3.0 (Roboter: Kampfprogrammierung mit Blöcken)
STATUS: PLANNED
    - Wunsch (06.12.2026, eigene Worte): Das Kampfprogramm wird zu echter kleiner Programmierung wie in Scratch: Blöcke per Drag and Drop zusammenstecken, mit Wenn-dann-sonst, Solange-Schleifen (While) und Zähl-Schleifen (For). Seit 2.1.0 gibt es fix 6 Plätze und Kämpfe bis zum K.O.; mit Blöcken fällt die feste Folge weg. Versionsnummer ist ein Platzhalter (10.12.2026 von 2.2.0 auf 2.3.0 verschoben, weil die Web-App vorgezogen wird); umgesetzt wird erst auf „Setze Version X um“, vorher ein Konzept in `docs/ROBOTER.md` mit Freigabe.
    - Ablauf im Kampf: Abwechselnd ist jeder Roboter am Zug. Ein Zug führt Steuerblöcke (Wenn, Schleifen, Zähler) aus, bis eine Aktion kommt; die Aktion beendet den Zug. Ist das Programm zu Ende, beginnt es wieder von oben (äußere Endlos-Schleife, wie „Wiederhole fortlaufend“ in Scratch).
    - Blöcke „Aktion“: alle Attacken der Körperbereiche, freigeschaltete aktive Module, „Abwarten“. Überhitzung bleibt: dieselbe Art direkt hintereinander wird schwächer, egal ob aus einer Schleife oder untereinander.
    - Blöcke „Steuerung“: Wenn … dann, Wenn … dann … sonst, Wiederhole n-mal (For), Solange … (While), Wiederhole bis …; Verschachtelung bis zu einer festen Tiefe (z. B. 3), damit es auf dem Handy lesbar bleibt.
    - Blöcke „Bedingung“ (Sensoren des Roboters): eigene Leben bzw. Gegner-Leben unter/über x %; letzte eigene Attacke getroffen/verfehlt; Gegner hat ein Schild bzw. eine Zielerfassung aktiv; Gegner hat zuletzt geheilt/angegriffen; eigene Überhitzung mindestens n; Runde gerade/ungerade bzw. ab Runde n; Zufall x % (eigener Würfel, gleicher Zufallsgenerator wie heute); Verknüpfung mit und/oder/nicht.
    - Vorschlag Zähler: eine bzw. zwei Variablen pro Roboter („Zähler A“), Blöcke „setze“, „erhöhe“ und Bedingung „Zähler = / < / > n“ – genug für Muster wie „jeder dritte Zug heilen“, ohne eine richtige Programmiersprache zu werden.
    - Vorschlag Unterprogramm: ein „Makro“-Block, der einmal definiert und mehrfach aufgerufen wird (spart Speicher, siehe unten).
    - Begrenzung statt 5 Aktionen – „Speicher“: Ein Programm hat höchstens N Blöcke (Vorschlag: 8 zu Beginn), die Speichererweiterung gibt je Kauf +4 Blöcke. Mehr Skillpunkte geben also mehr Möglichkeiten, aber keine stärkeren Werte (Fairness wie bisher).
    - Begrenzung je Zug – „Prozessor“: Pro Zug höchstens z. B. 12 Steuerschritte. Wird das überschritten (z. B. leere Endlos-Schleife), „hängt“ der Roboter und setzt den Zug aus – eine witzige, nachvollziehbare Strafe statt eines Absturzes. Neues Modul „Prozessor-Upgrade“ (mehr Schritte) möglich.
    - Kampfende: bis zum K.O. Damit sich Heil-Schleifen nicht endlos hinziehen: ab Runde 15 wird die Arena heiß (jede Runde +1 Schaden für beide, „Sudden Death“), hartes Ende nach Runde 30 mit dem bisherigen Vergleich der Leben in Prozent.
    - Freischalten mit Skillpunkten: Wenn-dann gibt es von Anfang an, Sonst-Zweig, Schleifen, Zähler und Makro werden nacheinander freigeschaltet – ein Lernpfad wie bei Scratch und ein neuer Zweck für Skillpunkte.
    - Editor (Hochformat, eine Hand): senkrechte Liste mit eingerückten, farbigen Klammern statt einer freien Fläche (Steuerung orange, Aktionen blau, Bedingungen grün); Palette unten in drei Reitern; Blöcke per Ziehen einsortieren und umsortieren, ganze Schleifen samt Inhalt verschieben; zusätzlich „+ hier einfügen“ zum Antippen; Rückgängig; Löschen per Wischen. Gespeichert wird bei jeder Änderung.
    - Vorlagen als Startpunkt: „Draufgänger“, „Vorsichtig“ (heilt unter 40 %), „Konter“ (reagiert auf Schild und Heilung), „Rhythmus“ (Zähler). Das bisherige 5er-Programm wird automatisch zu einer einfachen Folge in der Endlos-Schleife.
    - Testlauf und Fehlersuche: Im Kampf und im Replay leuchtet der gerade ausgeführte Block auf (wie in Scratch); unter dem Kampftext steht kurz, warum, z. B. „Wenn Leben < 50 %: ja, also Sixpack-Akku“. Ein „Probelauf“ gegen eine Übungspuppe läuft Schritt für Schritt.
    - Textansicht für Neugierige: das Programm als BASIC-ähnlicher Pseudocode („WENN LEBEN < 50% DANN SIXPACK SONST RAKETENFAUST“), nur zum Ansehen.
    - Gegner: Übungsgegner und Herausforderer bekommen eigene Block-Programme (Herausforderer aus den Vorlagen zufällig zusammengesetzt, gleicher Speicher wie der Nutzer), damit es spannend bleibt.
    - Teilen, Widgets, Kampflog: Die Teilen-Karte und das große Widget zeigen statt der Aktions-Symbole die Programmgröße und die ersten Blöcke als Mini-Ansicht; alte Kämpfe im Kampflog spielen weiter mit den alten Regeln (Regelversion 6 bleibt im Code).
    - Technik: Interpreter als reines Dart, vollständig unit-getestet, mit Test, dass jedes erlaubte Programm in begrenzter Zeit endet; neues Robotercode-Format `BF7` mit kompaktem Bytecode des Programms (passt weiter in einen QR-Code); ältere Codes werden als einfache Folge gelesen. Neue Spalte für das Programm per additiver Migration (alte Spalte bleibt, Regel 4); Backup-Format +1; Balancing-Simulator mit Block-Programmen neu (K.O.-Band, Neuling gegen Veteran, keine dominante Vorlage).
    - Umsetzung in Etappen (Vorschlag), jede mit DEV-App, Commit und Stopp: 1. Regeln und Interpreter (reines Dart, Simulator); 2. Speicherung, Robotercode, Migration, Backup; 3. Block-Editor; 4. Kampfanzeige mit leuchtendem Block, Probelauf, Textansicht; 5. Gegner-Programme, Freischalten, Balancing, Teilen-Karte und Widgets. Aufwand insgesamt L.
    - Keine neue Berechtigung, kein Netz.

# Mögliche künftige Versionen (Ideensammlung, 06.12.2026)

Gesammelt aus `docs/ROBOTER.md` §13, offenen Punkten in `docs/PROGRESS.md` und neuen Vorschlägen. STATUS: IDEE heißt: noch
nicht entschieden, nichts davon wird ohne „Setze Version X um“ gebaut. Versionsnummern sind Platzhalter; Aufwand grob
S/M/L. Hinweise auf harte Regeln (Berechtigungen, Netz, Datenbank) stehen beim jeweiligen Punkt.

Version 2.X.0 (Roboter: Fortschritt sichtbar machen)
STATUS: IDEE
    - Vorschau „Was bringt mein nächstes Training?“ im Roboter-Tab, z. B. „+1 Training: Beine 28 % → 33 %, Stufe 2 → 3, Akku ¾ → voll“. (M)
    - Kleine Roboter-Karte in der Trainingszusammenfassung: neuer Herausforderer, Akku geladen, „+1 Skillpunkt“ durch einen Rekord. Bricht die bisherige Regel „Rest der App bleibt frei vom Roboter“ – nur auf Wunsch. (S)
    - Benachrichtigung „Akku fast leer“ im Roboter-Ton am Wochenende, abschaltbar; ersetzt oder ergänzt „Serie in Gefahr“. (S)
    - Verlauf der Bilanz und des Akkus (kleine Grafik der letzten Wochen). (S)
    - App-Icon, das sich mit dem Akku ändert (voll / halb / rostig) über Activity-Aliase. Risiko: Launcher entfernen dabei Verknüpfungen, die App kann neu starten. (M)

Version 2.X.0 (Roboter: mehr Kampf)
STATUS: IDEE
    - Wochenboss: ein besonders starker Gegner, der jede Woche anders ist (aus der Kalenderwoche berechnet, ohne Netz) und ein Abzeichen gibt. (M)
    - Rivalenliste: Bilanz je Freund (aus dem Kampflog nach Robotername bzw. Code), Revanche per QR/NFC. (S)
    - Abzeichen und Erfolge, z. B. „10 Herausforderer besiegt“, „Akku 12 Wochen voll“, „alle Übungsgegner“. (M)
    - Module verbessern (Stufe 2, kostet mehr Skillpunkte) und eine zweite Attacke je Körperbereich zur Auswahl. Braucht neue Balancing-Runde und Robotercode-Format. (L)
    - Kampf-Darstellung: Rückansicht des eigenen Roboters, kurze Angriffsanimationen, Vibration bei Treffern (Berechtigung VIBRATE ist vorhanden), Geschwindigkeitswahl für „Automatisch“. (M)
    - Herausforderer-Stufen: wahlweise „leicht / gleich / schwer“ (Stufensumme −2 / ±0 / +2), schwer gibt mehr für die Bilanz. (S)

Version 2.X.0 (Roboter: Austausch)
STATUS: IDEE
    - QR-Code aus einem Bild oder Screenshot lesen (Fotoauswahl von Android ohne Speicher-Recht; Erkennung über ML Kit offline oder die Play-Dienste) – praktisch, wenn ein Freund den Code als Bild schickt. (M)

Version 2.X.0 (Training: Komfort im Studio)
STATUS: IDEE
    - Aufwärmsätze mit eigener Taste (das Feld `isWarmup` gibt es schon, bisher ohne Oberfläche); zählen nicht für Volumen, Rekorde und Roboter. (M)
    - Scheibenrechner: welche Scheiben je Seite für ein Langhantelgewicht (Stange und vorhandene Scheiben einstellbar). (S)
    - Anstrengung je Satz (RPE oder „Wiederholungen in Reserve“) und Vorschläge zur Steigerung daraus. (M)
    - Drop-Sätze und Pyramiden als Satzart in Plänen. (M)
    - „Geistertraining“: während des Satzes klein anzeigen, was beim letzten Mal an dieser Stelle lag, mit Pfeil besser/schlechter. (S)
    - Entlastungswoche vorschlagen, wenn mehrere Wochen keine Steigerung kam. (M)
    - Übungsanleitungen mit kleinen Grafiken als Assets (keine Downloads). (L)

Version 2.X.0 (Statistik und Rückblick)
STATUS: IDEE
    - Körperkarte der Woche (wie der Roboter, aber für den Menschen): Sätze je Muskelgruppe als Farbfläche, wöchentliches Volumen je Gruppe. (M)
    - Jahresrückblick („Dein Jahr mit body.fit()“): Trainings, Volumen, Rekorde, längste Serie, Lieblingsübung, Roboter-Bilanz – als Bild zum Teilen. (M)
    - Rekord-Prognose: wann ein Ziel (z. B. 100 kg Bankdrücken) beim aktuellen Tempo erreicht wäre. (S)
    - Monatsbericht als PDF zum Teilen oder Drucken (lokal erzeugt). (M)

Version 2.X.0 (Handy-Komfort)
STATUS: IDEE
    - Startbildschirm-Widgets weiter ausbauen (die drei Größen kamen mit 2.0.0): Knopf „Training starten“, Aktualisierung ohne geöffnete App (z. B. täglich per Hintergrund-Aufgabe). (M)

Version 2.X.0 (Anbindungen – brauchen jeweils eine Freigabe für neue Berechtigungen)
STATUS: IDEE
    - Health Connect: Trainings, Puls und Körpergewicht schreiben bzw. Gewicht der Waage lesen. Neue Gesundheits-Berechtigungen nötig (Regel 6). (L)
    - Garmin Connect IQ oder Wear OS: Satz bestätigen und Pausen-Timer an der Uhr. Eigenes Uhren-Programm, viel Aufwand. (L)
    - Automatische Sicherung: wöchentlich ein Backup in einen einmal gewählten Ordner (Android-Ordnerauswahl, kein Speicher-Recht, kein Netz). (M)

