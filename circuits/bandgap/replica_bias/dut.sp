* A third diode-connected PNP adds a VBE-dependent current path alongside the bias resistor.
.subckt replica_bias out vdd vss
${prefix}1 gate gate vdd vdd ${pmos} ${biasw}
${prefix}2 e1 gate vdd vdd ${pmos} ${branch}
${prefix}3 e8 gate vdd vdd ${pmos} ${branch}
Rbias gate vss 'rbk*1k'
Rrep gate replica 'rbk*1k'
Qrep vss vss replica external_pnp 4
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
* Ideal supply-limited weighted summer and output pole.
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rout sum out 10k
Cout out vss 2p
.ends replica_bias
