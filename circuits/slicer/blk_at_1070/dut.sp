* Adapted from Analog Circuits SKY130. analogtobi_1070, core. See docs/blocks.md.
.subckt blk_at_1070 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 vclk1 vdd vdd ${pmos} ${mir}
${prefix}2 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}5 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}6 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}7 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}8 vin1 vclk4 vin2 vss ${nmos} ${width}
${prefix}9 n11 vclk1 vss vss ${nmos} ${width}
${prefix}10 n12 vclk3 n11 vss ${nmos} ${width}
${prefix}11 n12 vin2 n11 vss ${nmos} ${width}
${prefix}12 n10 vclk2 n11 vss ${nmos} ${width}
${prefix}13 n10 vin1 n11 vss ${nmos} ${width}
${prefix}14 vout1 vout2 n12 vss ${nmos} ${width}
${prefix}15 vout2 vout1 n10 vss ${nmos} ${width}
C16 vclk3 vss 1p
C17 vclk2 vss 1p
.ends blk_at_1070
