* A common RC supply feeds the mirror while its PMOS wells remain at the main supply.
.subckt local_supply out vdd vss
Rfeed vdd local 2k
Cfeed local vss 8p
${prefix}1 gate gate local vdd ${pmos} ${biasw}
${prefix}2 e1 gate local vdd ${pmos} ${branch}
${prefix}3 e8 gate local vdd ${pmos} ${branch}
Rbias gate vss 'rbk*1k'
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
* Ideal supply-limited weighted summer and output pole.
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rout sum out 10k
Cout out vss 2p
.ends local_supply
