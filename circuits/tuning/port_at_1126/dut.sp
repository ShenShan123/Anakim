* Analog Circuits SKY130, analogtobi_1126. See docs/source-audit.md.
.subckt port_at_1126 ib1 vcont1 vdd vout1 vout2 vss
${prefix}1 vout2 n9 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n10 n7 vdd ${pmos} ${mir}
${prefix}4 n7 n10 n7 vdd ${pmos} ${mir}
${prefix}5 n7 n10 n7 vdd ${pmos} ${mir}
${prefix}6 n7 n10 n7 vdd ${pmos} ${mir}
${prefix}7 n7 n9 n7 vdd ${pmos} ${mir}
${prefix}8 n7 n9 n7 vdd ${pmos} ${mir}
${prefix}9 n7 n9 n7 vdd ${pmos} ${mir}
${prefix}10 n7 n9 n7 vdd ${pmos} ${mir}
${prefix}11 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 vdd vdd ${pmos} ${mir}
R13 n7 vcont1 10k
L14 n11 wireL14 1u
RL14 wireL14 n10 1
L15 n9 wireL15 1u
RL15 wireL15 n11 1
${prefix}16 vout2 n9 n8 vss ${nmos} ${width}
${prefix}17 vout1 n10 n8 vss ${nmos} ${width}
${prefix}18 n8 ib1 vss vss ${nmos} ${width}
${prefix}19 ib1 ib1 vss vss ${nmos} ${width}
${prefix}20 n6 ib1 vss vss ${nmos} ${width}
${prefix}21 n9 n10 n6 vss ${nmos} ${width}
${prefix}22 n10 n9 n6 vss ${nmos} ${width}
.ends port_at_1126
