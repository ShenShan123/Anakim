* Four active bridge arms. Strain is fractional resistance change.
.subckt bridge strain p m vdd vss
Rp1 vdd p R='10k*(1-v(strain))'
Rp2 p vss R='10k*(1+v(strain))'
Rm1 vdd m R='10k*(1+v(strain))'
Rm2 m vss R='10k*(1-v(strain))'
.ends bridge

.subckt diff_cell ip im op om vdd vss
${prefix}1 om ip src vss ${nmos} ${width}
${prefix}2 op im src vss ${nmos} ${width}
Rtail src vss 'rtk*1k'
Rp vdd op 'rlk*1k'
Rm vdd om 'rlk*1k'
Cp op vss 100f
Cm om vss 100f
.ends diff_cell

.subckt bridge_readout strain out vdd vss
Xgauge strain ip im vdd vss bridge
Xpre ip im op om vdd vss diff_cell
Eread buf vss vol='min(v(vdd),max(0,0.5*v(vdd)+av*v(op,om)))'
Rout buf out 1k
.ends bridge_readout
