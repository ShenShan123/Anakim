* Adapted from Analog Circuits SKY130. analogtobi_1547, core. See docs/blocks.md.
.subckt blk_at_1547 vb1 vb2 vdd vout1 vss
Q1 n14 n14 vss external_npn
Q2 n13 n13 vss external_npn
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n14 vss vss ${nmos} ${width}
${prefix}5 n11 n13 n10 vss ${nmos} ${width}
${prefix}6 n9 n12 n10 vss ${nmos} ${width}
${prefix}7 n10 n7 vss vss ${nmos} ${width}
${prefix}8 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n8 vb2 vss vss ${nmos} ${width}
${prefix}17 n6 vb2 vss vss ${nmos} ${width}
${prefix}18 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n8 vdd vdd ${pmos} ${mir}
R20 vb2 n6 10k
R21 vout1 n13 10k
R22 vout1 n12 10k
R23 n12 n14 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1547
