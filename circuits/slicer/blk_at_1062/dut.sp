* Adapted from Analog Circuits SKY130. analogtobi_1062, core. See docs/blocks.md.
.subckt blk_at_1062 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
C1 n11 n12 1p
${prefix}2 n12 vclk1 vss vss ${nmos} ${width}
${prefix}3 vout2 vclk2 vss vss ${nmos} ${width}
${prefix}4 vout2 vout1 vss vss ${nmos} ${width}
${prefix}5 vout1 vout2 vss vss ${nmos} ${width}
${prefix}6 vout1 vclk2 vss vss ${nmos} ${width}
${prefix}7 vout1 vin2 n8 vss ${nmos} ${width}
${prefix}8 vout2 vin1 n8 vss ${nmos} ${width}
${prefix}9 n8 vclk1 n11 vss ${nmos} ${width}
${prefix}10 n11 vclk2 n12 vss ${nmos} ${width}
${prefix}11 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vout1 vdd vdd ${pmos} ${mir}
${prefix}13 n10 vout2 vdd vdd ${pmos} ${mir}
${prefix}14 vout2 vout1 n9 vdd ${pmos} ${mir}
${prefix}15 vout1 vout2 n10 vdd ${pmos} ${mir}
${prefix}16 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}17 vout2 vclk1 vdd vdd ${pmos} ${mir}
.ends blk_at_1062
