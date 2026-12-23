* B selected, A quiet. Both inputs at midrail.
Vsup vdd 0 'vd'
Va a 0 '0.5*vd'
Vin vin 0 '0.5*vd' AC 1
Xdut a vin vdd out vdd 0 $top
Cl out 0 50f
.DATA candidates rid width rsk rlk cpf
.ENDDATA
.ac dec 1 1meg 100meg SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac signal1m find vm(out) at=1meg
.measure ac signal100m find vm(out) at=100meg
.end
