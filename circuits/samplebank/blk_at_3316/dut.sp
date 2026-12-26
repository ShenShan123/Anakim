* Adapted from Analog Circuits SKY130. analogtobi_3316, core. See docs/blocks.md.
.subckt blk_at_3316 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 vb1 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 vb3 vb2 vss ${nmos} ${width}
${prefix}9 vb3 vb2 vss vss ${nmos} ${width}
${prefix}10 vb2 n11 vss vss ${nmos} ${width}
${prefix}11 n11 n11 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 vb3 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}16 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}17 n14 vclk1 vss vss ${nmos} ${width}
${prefix}18 n13 vclk2 vss vss ${nmos} ${width}
C19 n15 vout1 1p
C20 n14 n13 1p
.ends blk_at_3316
