* Adapted from Analog Circuits SKY130. analogtobi_3362, core. See docs/blocks.md.
.subckt blk_at_3362 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n10 vss ${nmos} ${width}
${prefix}2 n9 n17 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n8 vdd vdd ${pmos} ${mir}
R12 n11 vss 10k
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n8 vb1 n11 vss ${nmos} ${width}
${prefix}15 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}16 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}17 n16 vclk1 vss vss ${nmos} ${width}
${prefix}18 n15 vclk2 vss vss ${nmos} ${width}
C19 n17 vout1 1p
C20 n16 n15 1p
.ends blk_at_3362
