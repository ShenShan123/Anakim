* Adapted from Analog Circuits SKY130. analogtobi_3431, core. See docs/blocks.md.
.subckt blk_at_3431 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 n10 n13 ${pmos} ${mir}
${prefix}2 n11 vss n10 n13 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n8 n9 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n7 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 vb1 vdd vdd ${pmos} ${mir}
R14 n9 n7 10k
${prefix}15 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}16 n17 vclk2 n18 vss ${nmos} ${width}
${prefix}17 n17 vclk1 vss vss ${nmos} ${width}
${prefix}18 n16 vclk2 vss vss ${nmos} ${width}
C19 n18 vout1 1p
C20 n17 n16 1p
.ends blk_at_3431
