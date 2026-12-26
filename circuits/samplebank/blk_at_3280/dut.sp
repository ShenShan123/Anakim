* Adapted from Analog Circuits SKY130. analogtobi_3280, core. See docs/blocks.md.
.subckt blk_at_3280 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n14 n13 n8 n12 ${pmos} ${mir}
${prefix}4 n9 vss n8 n12 ${pmos} ${mir}
${prefix}5 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 vss vss ${nmos} ${width}
${prefix}7 n10 n9 vss vss ${nmos} ${width}
${prefix}8 n14 n14 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 n6 n7 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vdd vdd ${pmos} ${mir}
R12 vdd n7 10k
${prefix}13 n14 n7 vss vss ${nmos} ${width}
${prefix}14 n7 n7 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}18 n12 vclk2 n13 vss ${nmos} ${width}
${prefix}19 n12 vclk1 vss vss ${nmos} ${width}
${prefix}20 n11 vclk2 vss vss ${nmos} ${width}
C21 n13 vout1 1p
C22 n12 n11 1p
.ends blk_at_3280
