* Adapted from Analog Circuits SKY130. analogtobi_3434, core. See docs/blocks.md.
.subckt blk_at_3434 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 n9 n13 ${pmos} ${mir}
${prefix}2 n10 vss n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n10 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n10 vss vss ${nmos} ${width}
${prefix}7 n14 n10 vss vss ${nmos} ${width}
${prefix}8 n7 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n8 vb1 vdd vdd ${pmos} ${mir}
R12 n11 vss 10k
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 vb1 n8 n11 vss ${nmos} ${width}
${prefix}15 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}16 n17 vclk2 n18 vss ${nmos} ${width}
${prefix}17 n17 vclk1 vss vss ${nmos} ${width}
${prefix}18 n16 vclk2 vss vss ${nmos} ${width}
C19 n18 vout1 1p
C20 n17 n16 1p
.ends blk_at_3434
