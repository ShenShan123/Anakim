* Adapted from Analog Circuits SKY130. analogtobi_1051, core. See docs/blocks.md.
.subckt blk_at_1051 vclk1 vclk2 vclk3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n13 n14 vdd ${pmos} ${mir}
${prefix}2 vout2 n12 n15 vdd ${pmos} ${mir}
${prefix}3 n14 vout2 n9 vdd ${pmos} ${mir}
${prefix}4 n15 vout1 n9 vdd ${pmos} ${mir}
${prefix}5 n9 vclk3 vdd vdd ${pmos} ${mir}
${prefix}6 n13 vin2 n11 vdd ${pmos} ${mir}
${prefix}7 n12 vin1 n11 vdd ${pmos} ${mir}
${prefix}8 n11 vclk1 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 vclk2 vss vss ${nmos} ${width}
${prefix}10 vout1 vout2 vss vss ${nmos} ${width}
${prefix}11 vout2 vout1 vss vss ${nmos} ${width}
${prefix}12 vout2 vclk2 vss vss ${nmos} ${width}
${prefix}13 n13 vclk2 vss vss ${nmos} ${width}
${prefix}14 n12 vclk2 vss vss ${nmos} ${width}
${prefix}15 n10 vdd vss vss ${nmos} ${width}
${prefix}16 n12 n13 n10 vss ${nmos} ${width}
${prefix}17 n13 n12 n10 vss ${nmos} ${width}
.ends blk_at_1051
