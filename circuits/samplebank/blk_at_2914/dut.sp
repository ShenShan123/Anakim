* Adapted from Analog Circuits SKY130. analogtobi_2914, core. See docs/blocks.md.
.subckt blk_at_2914 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 n10 n14 ${pmos} ${mir}
${prefix}2 n12 vss n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb2 vss vss ${nmos} ${width}
${prefix}13 vb2 vb2 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n9 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}17 n10 vclk2 n11 vss ${nmos} ${width}
C18 n11 vout1 1p
C19 n10 vss 1p
.ends blk_at_2914
