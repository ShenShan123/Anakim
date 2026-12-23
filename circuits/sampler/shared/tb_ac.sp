* Track mode at midrail.
Vsup vdd 0 'vd'
Vin vin 0 '0.5*vd' AC 1
Xdut vin vdd out vdd 0 $top
Cl out 0 100f
.DATA candidates rid width rsk cpf leakmeg
.ENDDATA
.ac dec 1 1meg 100meg SWEEP DATA=candidates
.measure ac row_id param='rid'
.measure ac signal1m find vm(out) at=1meg
.measure ac signal100m find vm(out) at=100meg
.end
