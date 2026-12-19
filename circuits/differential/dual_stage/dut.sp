.subckt diff_cell ip im op om vdd vss
${prefix}1 om ip src vss ${nmos} ${width}
${prefix}2 op im src vss ${nmos} ${width}
Rtail src vss 'rtk*1k'
Rp vdd op 'rlk*1k'
Rm vdd om 'rlk*1k'
Cp op vss 100f
Cm om vss 100f
.ends diff_cell

.subckt restore ip im op om vdd vss
Ep op vss vol='0.7*v(vdd)+0.5*v(ip,im)'
Em om vss vol='0.7*v(vdd)-0.5*v(ip,im)'
.ends restore
.subckt dual_stage ip im op om vdd vss
Xfront ip im a b vdd vss diff_cell
Xcm a b p m vdd vss restore
Xback p m op om vdd vss diff_cell
.ends dual_stage
