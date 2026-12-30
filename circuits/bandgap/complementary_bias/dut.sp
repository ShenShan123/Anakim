* A resistor-fed NMOS mirror sinks the PMOS programming current.
.subckt complementary_bias out vdd vss
${prefix}1 gate gate vdd vdd ${pmos} ${biasw}
${prefix}2 e1 gate vdd vdd ${pmos} ${branch}
${prefix}3 e8 gate vdd vdd ${pmos} ${branch}
Rset vdd bn 'rbk*1k'
${prefix}4 bn bn vss vss ${nmos} ${biasw}
${prefix}5 gate bn vss vss ${nmos} ${biasw}
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
* Ideal supply-limited weighted summer and output pole.
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rout sum out 10k
Cout out vss 2p
.ends complementary_bias
