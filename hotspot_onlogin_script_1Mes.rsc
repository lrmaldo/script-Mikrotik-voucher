:local username $user
:if ($username = "") do={
   :set username "user_default"
}

:local ahora [/system clock get time]
:local fechaActual [/system clock get date]
:local dias 30

:local anio [:pick $fechaActual 0 4]
:local mes [:pick $fechaActual 5 7]
:local dia [:pick $fechaActual 8 10]

:set dia [:tonum $dia]
:set mes [:tonum $mes]
:set anio [:tonum $anio]

:set dia ($dia + $dias)

:local mesesMikrotik {"jan";"feb";"mar";"apr";"may";"jun";"jul";"aug";"sep";"oct";"nov";"dec"}
:local mesesEsp {"ene";"feb";"mar";"abr";"may";"jun";"jul";"ago";"sep";"oct";"nov";"dic"}
:local mesesCompletos {"enero";"febrero";"marzo";"abril";"mayo";"junio";"julio";"agosto";"septiembre";"octubre";"noviembre";"diciembre"}
:local diasMes {31;28;31;30;31;30;31;31;30;31;30;31}

:if (($anio % 4) = 0) do={
   :set ($diasMes->1) 29
}

:local numMes ($mes - 1)
:local diasEnMes [:pick $diasMes $numMes]

:if ($dia > $diasEnMes) do={
   :set dia ($dia - $diasEnMes)
   :set numMes ($numMes + 1)
   
   :if ($numMes > 11) do={
       :set numMes 0
       :set anio ($anio + 1)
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

:local diaInicio [:pick $fechaActual 8 10]
:local mesNumInicio [:tonum [:pick $fechaActual 5 7]]
:local anioInicio [:pick $fechaActual 0 4]
:local mesTextoInicio [:pick $mesesCompletos ($mesNumInicio - 1)]
:local fechaEspanolInicio ($diaInicio . " de " . $mesTextoInicio . " de " . $anioInicio)

:local comentarioActual [/ip hotspot user get [find name=$username] comment]
:local yaConfigurado false

:if ([:len $comentarioActual] > 0) do={
    :if ([:find $comentarioActual "Inicio:"] != "") do={
        :set yaConfigurado true
    }
}

:if (!$yaConfigurado) do={
    /ip hotspot user set [find name=$username] comment="Inicio: $fechaEspanolInicio $ahora, Expira: $fechaEspanol $ahora"
    
    :local schedulerName "$username-expira"
    /system scheduler remove [find name=$schedulerName]
      /system scheduler add name=$schedulerName interval=0 on-event=("/ip hotspot user disable [find name=$username]; /ip hotspot active remove [find user=$username]; /system scheduler remove [find name=$schedulerName]; :log warning \"Usuario $username expirado y deshabilitado\";") start-date=$fechaFinal start-time=$ahora

    :log warning "Usuario $username iniciado, expira el $fechaEspanol a las $ahora"
} else {
    :log warning "Usuario $username ha iniciado sesión nuevamente (configuración existente)"
}
