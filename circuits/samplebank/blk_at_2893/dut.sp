* Adapted from Analog Circuits SKY130. analogtobi_2893, core. See docs/blocks.md.
.subckt blk_at_2893 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 n10 n14 ${pmos} ${mir}
${prefix}2 n12 vss n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n17 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n9 vss vss ${nmos} ${width}
${prefix}15 n7 n9 vss vss ${nmos} ${width}
${prefix}16 n9 n7 vdd vdd ${pmos} ${mir}
R17 vdd n9 10k
R18 vdd n7 10k
${prefix}19 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}20 n10 vclk2 n11 vss ${nmos} ${width}
C21 n11 vout1 1p
C22 n10 vss 1p
.ends blk_at_2893
