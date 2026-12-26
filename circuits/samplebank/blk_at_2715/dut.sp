* Adapted from Analog Circuits SKY130. analogtobi_2715, core. See docs/blocks.md.
.subckt blk_at_2715 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n14 vss n13 vss ${nmos} ${width}
${prefix}4 n11 n12 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb2 vss vss ${nmos} ${width}
${prefix}15 n8 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n10 vdd vdd ${pmos} ${mir}
R18 vb2 n8 10k
${prefix}19 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}20 n11 vclk2 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
.ends blk_at_2715
