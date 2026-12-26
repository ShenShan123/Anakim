* AnalogToBi 950 with resistive startup
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_tobi_start out vdd vss
${prefix}22 out net23 vdd vdd ${pmos} ${mir}
${prefix}21 out net16 vdd vdd ${pmos} ${mir}
${prefix}20 net44 net35 vdd vdd ${pmos} ${mir}
${prefix}16 net37 net31 vdd vdd ${pmos} ${mir}
${prefix}15 net39 net35 vdd vdd ${pmos} ${mir}
${prefix}14 net35 net35 vdd vdd ${pmos} ${mir}
${prefix}13 net31 net31 vdd vdd ${pmos} ${mir}
${prefix}11 net55 net23 vdd vdd ${pmos} ${mir}
${prefix}10 net55 net16 vdd vdd ${pmos} ${mir}
${prefix}6 net19 net23 vdd vdd ${pmos} ${mir}
${prefix}5 net17 net16 vdd vdd ${pmos} ${mir}
${prefix}4 net23 net23 vdd vdd ${pmos} ${mir}
${prefix}1 net16 net16 vdd vdd ${pmos} ${mir}
${prefix}0 net5 net16 vdd vdd ${pmos} ${mir}
${prefix}24 out net44 vss vss ${nmos} ${width}
${prefix}23 net44 net44 vss vss ${nmos} ${width}
${prefix}19 net39 net39 net40 net40 ${nmos} ${width}
${prefix}18 net37 net39 net36 net36 ${nmos} ${width}
${prefix}17 net35 net37 vss vss ${nmos} ${width}
${prefix}12 net31 net55 vss vss ${nmos} ${width}
${prefix}9 net19 net19 net57 vss ${nmos} ${width}
${prefix}8 net17 net19 net58 vss ${nmos} ${width}
${prefix}7 net23 net17 vss vss ${nmos} ${width}
${prefix}3 net16 net5 net60 vss ${nmos} ${width}
${prefix}2 net5 net5 net59 vss ${nmos} ${width}
R4 out vss 10k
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
Gtrim vdd out cur='vb*1u*v(vdd,vss)/vd'
.ends git_tobi_start
