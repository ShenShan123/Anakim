* Adapted from Analog Circuits SKY130. analogtobi_2769, core. See docs/blocks.md.
.subckt blk_at_2769 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n11 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vss n12 n15 ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n8 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n9 vdd vdd ${pmos} ${mir}
R14 vb2 vss 10k
${prefix}15 n9 n11 vb2 vss ${nmos} ${width}
${prefix}16 n11 vb2 vss vss ${nmos} ${width}
${prefix}17 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}20 n10 vclk2 n11 vss ${nmos} ${width}
C21 n11 vout1 1p
C22 n10 vss 1p
.ends blk_at_2769
