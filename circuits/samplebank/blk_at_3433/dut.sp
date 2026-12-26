* Adapted from Analog Circuits SKY130. analogtobi_3433, core. See docs/blocks.md.
.subckt blk_at_3433 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 n9 n13 ${pmos} ${mir}
${prefix}2 n11 vss n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n7 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
R10 n8 vss 10k
${prefix}11 vb1 n10 n8 vss ${nmos} ${width}
${prefix}12 n10 n8 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}16 n17 vclk2 n18 vss ${nmos} ${width}
${prefix}17 n17 vclk1 vss vss ${nmos} ${width}
${prefix}18 n16 vclk2 vss vss ${nmos} ${width}
C19 n18 vout1 1p
C20 n17 n16 1p
.ends blk_at_3433
