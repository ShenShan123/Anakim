* Adapted from Analog Circuits SKY130. analogtobi_1057, core. See docs/blocks.md.
.subckt blk_at_1057 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vin3 vout1 vout2 vss
${prefix}1 n11 vclk4 vss vss ${nmos} ${width}
${prefix}2 n16 vout2 n11 vin3 ${nmos} ${width}
${prefix}3 n15 vout1 n11 vin3 ${nmos} ${width}
${prefix}4 vout1 vin2 n16 vin3 ${nmos} ${width}
${prefix}5 vout2 vin1 n15 vin3 ${nmos} ${width}
${prefix}6 n13 vclk3 vss vss ${nmos} ${width}
${prefix}7 vout2 vout1 n13 n13 ${nmos} ${width}
${prefix}8 vout1 vout2 n13 n13 ${nmos} ${width}
${prefix}9 n14 vclk2 vss vss ${nmos} ${width}
${prefix}10 n12 vclk2 vss vss ${nmos} ${width}
${prefix}11 vout2 n12 vdd vdd ${pmos} ${mir}
${prefix}12 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}13 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}14 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vout1 vdd vdd ${pmos} ${mir}
${prefix}16 n12 vout2 vdd vdd ${pmos} ${mir}
.ends blk_at_1057
