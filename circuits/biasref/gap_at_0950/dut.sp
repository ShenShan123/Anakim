* Analog Circuits SKY130, analogtobi_0950. See docs/source-audit.md.
.subckt gap_at_0950 vdd vout1 vss
${prefix}1 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}3 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}4 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n4 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n5 n4 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 n4 n4 vdd vdd ${pmos} ${mir}
${prefix}14 n15 n4 vdd vdd ${pmos} ${mir}
${prefix}15 vout1 n14 vss vss ${nmos} ${width}
${prefix}16 n14 n14 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n13 n13 ${nmos} ${width}
${prefix}18 n11 n12 n10 n10 ${nmos} ${width}
${prefix}19 n9 n11 vss vss ${nmos} ${width}
${prefix}20 n8 n16 vss vss ${nmos} ${width}
${prefix}21 n6 n6 n17 vss ${nmos} ${width}
${prefix}22 n5 n6 n18 vss ${nmos} ${width}
${prefix}23 n7 n5 vss vss ${nmos} ${width}
${prefix}24 n4 n15 n20 vss ${nmos} ${width}
${prefix}25 n15 n15 n19 vss ${nmos} ${width}
R26 vout1 vss 10k
R27 n13 vss 10k
R28 n16 vss 10k
R29 n17 vss 10k
R30 n20 n21 10k
D31 n10 vss external_d
.model external_d D is=1e-14 n=1 rs=1
D32 n18 vss external_d
D33 n19 vss external_d
D34 n21 vss external_d
.ends gap_at_0950
