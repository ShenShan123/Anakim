* Two-pole low-pass output for the fractional reference.
.subckt lowpass_reference out vdd vss
${prefix}1 gate gate vdd vdd ${pmos} ${biasw}
${prefix}2 e1 gate vdd vdd ${pmos} ${branch}
${prefix}3 e8 gate vdd vdd ${pmos} ${branch}
Rbias gate vss 'rbk*1k'
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
* Ideal supply-limited weighted summer and output pole.
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rfirst sum pole 10k
Cfirst pole vss 5p
Rout pole out 10k
Cout out vss 2p
.ends lowpass_reference
