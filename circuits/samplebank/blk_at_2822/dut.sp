* Adapted from Analog Circuits SKY130. analogtobi_2822, core. See docs/blocks.md.
.subckt blk_at_2822 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n8 n12 n14 vss ${nmos} ${width}
${prefix}3 n14 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n9 vss vss ${nmos} ${width}
${prefix}8 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 vb2 vb1 vss ${nmos} ${width}
${prefix}11 vb2 vb1 vss vss ${nmos} ${width}
${prefix}12 vb1 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}18 n11 vclk2 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
.ends blk_at_2822
