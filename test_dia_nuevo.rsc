:local username $user
:if ($username = "") do={
   :set username "user_default"
}

:local ahora [/system clock get time]
:local fechaActual [/system clock get date]
:local dias 1

:local anio [:pick $fechaActual 0 4]
:local mes [:pick $fechaActual 5 7]
:local dia [:pick $fechaActual 8 10]

:set dia [:tonum $dia]
:set mes [:tonum $mes]
:set anio [:tonum $anio]

:put ("Fecha actual: " . $fechaActual)
:put ("Hora actual: " . $ahora)
:put ("Dia: " . $dia)
:put ("Mes: " . $mes)
:put ("Año: " . $anio)

:set dia ($dia + $dias)

:local mesesMikrotik {"jan";"feb";"mar";"apr";"may";"jun";"jul";"aug";"sep";"oct";"nov";"dec"}
:local mesesEsp {"ene";"feb";"mar";"abr";"may";"jun";"jul";"ago";"sep";"oct";"nov";"dic"}
:local mesesCompletos {"enero";"febrero";"marzo";"abril";"mayo";"junio";"julio";"agosto";"septiembre";"octubre";"noviembre";"diciembre"}
:local diasMes {31;28;31;30;31;30;31;31;30;31;30;31}

:if (($anio % 4) = 0) do={
   :set ($diasMes->1) 29
   :put ("Año bisiesto detectado")
}

:local numMes ($mes - 1)
:put ("Índice del mes actual: " . $numMes)

:local diasEnMes [:pick $diasMes $numMes]
:put ("Días en el mes actual: " . $diasEnMes)

:if ($dia > $diasEnMes) do={
   :set dia ($dia - $diasEnMes)
   :set numMes ($numMes + 1)
   :put ("Cambio al mes siguiente. Nuevo día: " . $dia . " Nuevo mes: " . ($numMes + 1))
   
   :if ($numMes > 11) do={
       :set numMes 0
       :set anio ($anio + 1)
       :put ("Cambio de año. Nuevo año: " . $anio)
   }
}

:if ($dia < 10) do={
   :set dia ("0" . $dia)
}

:local mesMikrotik [:pick $mesesMikrotik $numMes]
:local mesCorto [:pick $mesesEsp $numMes]
:local mesTexto [:pick $mesesCompletos $numMes]
:local fechaEspanol ($dia . " de " . $mesTexto . " de " . $anio)
:local fechaFinal ($mesMikrotik . "/" . $dia . "/" . $anio)

:put ("Fecha en español: " . $fechaEspanol)
:put ("Fecha para scheduler: " . $fechaFinal)

:local schedulerName "$username-expira"
:put ("Nombre de scheduler: " . $schedulerName)
:put ("Comando scheduler: system scheduler add name=$schedulerName interval=0 on-event=\"/system identity print\" start-date=$fechaFinal start-time=$ahora")

:put ("ADVERTENCIA: Este es un test. No se ha creado ningún usuario ni scheduler real.")
