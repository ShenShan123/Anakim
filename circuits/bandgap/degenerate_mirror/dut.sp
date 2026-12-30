* Separate source resistors provide local feedback in the reference and both output branches.
.subckt degenerate_mirror out vdd vss
Rset vdd src 2k
Rs1 vdd src1 2k
Rs8 vdd src8 2k
${prefix}1 gate gate src vdd ${pmos} ${biasw}
${prefix}2 e1 gate src1 vdd ${pmos} ${branch}
${prefix}3 e8 gate src8 vdd ${pmos} ${branch}
Rbias gate vss 'rbk*1k'
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
* Ideal supply-limited weighted summer and output pole.
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rout sum out 10k
Cout out vss 2p
.ends degenerate_mirror
