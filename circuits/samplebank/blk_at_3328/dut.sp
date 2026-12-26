* Adapted from Analog Circuits SKY130. analogtobi_3328, core. See docs/blocks.md.
.subckt blk_at_3328 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n9 vss ${nmos} ${width}
${prefix}2 n6 n12 n9 vss ${nmos} ${width}
${prefix}3 n9 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n7 vss vss ${nmos} ${width}
${prefix}8 n14 n8 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
R12 vdd n8 10k
${prefix}13 n13 n8 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}18 n11 vclk2 n12 vss ${nmos} ${width}
${prefix}19 n11 vclk1 vss vss ${nmos} ${width}
${prefix}20 n10 vclk2 vss vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 n10 1p
.ends blk_at_3328
