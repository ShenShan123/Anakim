* AnalogToBi 950 with resistive startup and a weighted 1:8 PNP pair
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_tobi_ptat out vdd vss
${prefix}22 ref net23 vdd vdd ${pmos} ${biasw}
${prefix}21 ref net16 vdd vdd ${pmos} ${biasw}
${prefix}20 net44 net35 vdd vdd ${pmos} ${biasw}
${prefix}16 net37 net31 vdd vdd ${pmos} ${biasw}
${prefix}15 net39 net35 vdd vdd ${pmos} ${biasw}
${prefix}14 net35 net35 vdd vdd ${pmos} ${biasw}
${prefix}13 net31 net31 vdd vdd ${pmos} ${biasw}
${prefix}11 net55 net23 vdd vdd ${pmos} ${biasw}
${prefix}10 net55 net16 vdd vdd ${pmos} ${biasw}
${prefix}6 net19 net23 vdd vdd ${pmos} ${biasw}
${prefix}5 net17 net16 vdd vdd ${pmos} ${biasw}
${prefix}4 net23 net23 vdd vdd ${pmos} ${biasw}
${prefix}1 net16 net16 vdd vdd ${pmos} ${biasw}
${prefix}0 net5 net16 vdd vdd ${pmos} ${biasw}
${prefix}24 ref net44 vss vss ${nmos} ${biasw}
${prefix}23 net44 net44 vss vss ${nmos} ${biasw}
${prefix}19 net39 net39 net40 net40 ${nmos} ${biasw}
${prefix}18 net37 net39 net36 net36 ${nmos} ${biasw}
${prefix}17 net35 net37 vss vss ${nmos} ${biasw}
${prefix}12 net31 net55 vss vss ${nmos} ${biasw}
${prefix}9 net19 net19 net57 vss ${nmos} ${biasw}
${prefix}8 net17 net19 net58 vss ${nmos} ${biasw}
${prefix}7 net23 net17 vss vss ${nmos} ${biasw}
${prefix}3 net16 net5 net60 vss ${nmos} ${biasw}
${prefix}2 net5 net5 net59 vss ${nmos} ${biasw}
R4 ref vss 10k
R3 net40 vss 10k
R2 net55 vss 10k
R1 net57 vss 10k
R0 net60 net61 10k
D3 net36 vss refd
D2 net58 vss refd
D1 net59 vss refd
D0 net61 vss refd
.model refd D is=1e-14 n=1 rs=1
Rstart net16 vss 300k
Rbias vdd gate 'rbk*1k'
${prefix}sink gate ref vss vss ${nmos} ${biasw}
${prefix}e1 e1 gate vdd vdd ${pmos} ${branch}
${prefix}e8 e8 gate vdd vdd ${pmos} ${branch}
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
Esum sum vss vol='min(v(vdd),max(0,0.40*(v(e1)+kptat*(v(e1)-v(e8)))))'
Rout sum out 10k
Cout out vss 2p
.ends git_tobi_ptat
