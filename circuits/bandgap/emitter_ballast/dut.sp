* Matched series ballast on the two PNP emitters. Sense at the emitter terminals.
.subckt emitter_ballast out vdd vss
${prefix}1 gate gate vdd vdd ${pmos} ${biasw}
${prefix}2 b1 gate vdd vdd ${pmos} ${branch}
${prefix}3 b8 gate vdd vdd ${pmos} ${branch}
Re1 b1 e1 20k
Re8 b8 e8 20k
Rbias gate vss 'rbk*1k'
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
* Ideal supply-limited weighted summer and output pole.
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rout sum out 10k
Cout out vss 2p
.ends emitter_ballast
