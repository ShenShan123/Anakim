* Adapted from Analog Circuits SKY130. analogtobi_1075, core. See docs/blocks.md.
.subckt blk_at_1075 vclk1 vdd vin1 vin2 vout1 vout2 vout3 vout4 vss
${prefix}1 vout4 vin2 vss vss ${nmos} ${width}
${prefix}2 vout4 n12 vss vss ${nmos} ${width}
${prefix}3 vout3 n12 vss vss ${nmos} ${width}
${prefix}4 vout3 vin1 vss vss ${nmos} ${width}
${prefix}5 n10 vclk1 vss vss ${nmos} ${width}
${prefix}6 n9 vclk1 vss vss ${nmos} ${width}
${prefix}7 vout1 vclk1 vss vss ${nmos} ${width}
${prefix}8 vout2 vclk1 vss vss ${nmos} ${width}
${prefix}9 vout2 vout1 vss vss ${nmos} ${width}
${prefix}10 vout1 vout2 vss vss ${nmos} ${width}
${prefix}11 vout4 vin2 vdd vdd ${pmos} ${mir}
${prefix}12 vout4 n12 vdd vdd ${pmos} ${mir}
${prefix}13 vout3 n12 vdd vdd ${pmos} ${mir}
${prefix}14 vout3 vin1 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vclk1 vdd vdd ${pmos} ${mir}
${prefix}16 n10 vout4 n11 n11 ${pmos} ${mir}
${prefix}17 n9 vout3 n11 n11 ${pmos} ${mir}
${prefix}18 vout2 vout1 n10 n11 ${pmos} ${mir}
${prefix}19 vout1 vout2 n9 n11 ${pmos} ${mir}
.ends blk_at_1075
