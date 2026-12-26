* Adapted from Analog Circuits SKY130. analogtobi_2864, core. See docs/blocks.md.
.subckt blk_at_2864 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n11 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb2 vss vss ${nmos} ${width}
${prefix}13 n8 vb2 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n10 vdd vdd ${pmos} ${mir}
R16 vb2 n8 10k
${prefix}17 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}18 n11 vclk2 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
.ends blk_at_2864
