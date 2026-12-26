* Adapted from Analog Circuits SKY130. analogtobi_2683, core. See docs/blocks.md.
.subckt blk_at_2683 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 vout1 n13 vss vss ${nmos} ${width}
${prefix}3 n12 vss n11 vss ${nmos} ${width}
${prefix}4 n9 n10 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}17 n9 vclk2 n10 vss ${nmos} ${width}
C18 n10 vout1 1p
C19 n9 vss 1p
.ends blk_at_2683
