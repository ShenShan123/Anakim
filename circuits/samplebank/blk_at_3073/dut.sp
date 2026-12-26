* Adapted from Analog Circuits SKY130. analogtobi_3073, core. See docs/blocks.md.
.subckt blk_at_3073 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 vout1 n13 n9 n14 ${pmos} ${mir}
${prefix}4 n13 vss n9 n14 ${pmos} ${mir}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 vb3 vb2 vss ${nmos} ${width}
${prefix}11 vb3 vb2 vss vss ${nmos} ${width}
${prefix}12 vb2 n15 vss vss ${nmos} ${width}
${prefix}13 n15 n15 vss vss ${nmos} ${width}
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}15 vb3 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}18 n12 vclk2 n13 vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 vss 1p
.ends blk_at_3073
