:local username $user
:if ($username = "") do={
   :set username "user_default"
}

:local ahora [/system clock get time]
:local horaActual [:pick $ahora 0 2]
:local minActual [:pick $ahora 3 5]
:local segActual [:pick $ahora 6 8]

:local fechaActual [/system clock get date]

:local dias 1

:local dia [:pick $fechaActual 4 6]
:local mes [:pick $fechaActual 0 3]
:local anio [:pick $fechaActual 7 11]

:set dia [:tonum $dia]
:set dia ($dia + $dias)

:local meses {"jan";"feb";"mar";"apr";"may";"jun";"jul";"aug";"sep";"oct";"nov";"dec"}
:local diasMes {31;28;31;30;31;30;31;31;30;31;30;31}

:local numMes 0
:foreach m,i in=$meses do={
   :if ($m = $mes) do={
       :set numMes $i
   }
}

:if (($anio % 4) = 0) do={
   :set ($diasMes->1) 29
}

:local diasEnMes [:pick $diasMes $numMes]
:if ($dia > $diasEnMes) do={
   :set dia ($dia - $diasEnMes)
   :set numMes ($numMes + 1)
   
   :if ($numMes > 11) do={
       :set numMes 0
       :set anio ($anio + 1)
   }
}

:set mes [:pick $meses $numMes]

:if ($dia < 10) do={
   :set dia ("0" . $dia)
}

:local fechaFinal ($mes . "/" . $dia . "/" . $anio)

/ip hotspot user set [find name=$username] comment="Expira: $fechaFinal $ahora"

:local schedulerName "$username-expira"
/system scheduler remove [find name=$schedulerName]

:delay 1

/system scheduler add name=$schedulerName interval=0 on-event=("/ip hotspot user remove [find name=$username]; /ip hotspot active remove [find user=$username]; /system scheduler remove [find name=$schedulerName]; :log warning \"Usuario $username expirado y removido\";") start-date=$fechaFinal start-time=$ahora

:log warning "Usuario $username iniciado, expira el $fechaFinal a las $ahora"