* Cascoded PMOS branches isolate the external PNP pair from the supply.
.subckt cascode_reference out vdd vss
Ebp bp vss vol='0.25*v(vdd)'
${prefix}1 gate gate vdd vdd ${pmos} ${biasw}
${prefix}2 a gate vdd vdd ${pmos} ${branch}
${prefix}3 b gate vdd vdd ${pmos} ${branch}
${prefix}4 e1 bp a vdd ${pmos} ${branch}
${prefix}5 e8 bp b vdd ${pmos} ${branch}
Rbias gate vss 'rbk*1k'
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
* Ideal supply-limited weighted summer and output pole.
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rout sum out 10k
Cout out vss 2p
.ends cascode_reference
