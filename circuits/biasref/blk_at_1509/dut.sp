* Adapted from Analog Circuits SKY130. analogtobi_1509, core. See docs/blocks.md.
.subckt blk_at_1509 vb1 vb2 vb3 vdd vout1 vss
Q1 n19 n19 vss external_npn
Q2 n18 n18 vss external_npn
${prefix}3 n14 n16 n9 n11 ${pmos} ${mir}
${prefix}4 n15 n18 n9 n11 ${pmos} ${mir}
${prefix}5 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vb3 n13 vdd ${pmos} ${mir}
${prefix}7 vout1 vb3 n12 vdd ${pmos} ${mir}
${prefix}8 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n15 vb2 vss vss ${nmos} ${width}
${prefix}11 n14 vb2 vss vss ${nmos} ${width}
${prefix}12 n10 n7 n15 vss ${nmos} ${width}
${prefix}13 vout1 n7 n14 vss ${nmos} ${width}
${prefix}14 n19 n7 vss vss ${nmos} ${width}
${prefix}15 n7 n7 n19 vss ${nmos} ${width}
${prefix}16 n7 n8 vdd vdd ${pmos} ${mir}
R17 vdd n17 10k
R18 n8 vss 10k
${prefix}19 n8 n8 n17 vdd ${pmos} ${mir}
R20 vout1 n18 10k
R21 vout1 n16 10k
R22 n16 n19 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1509
