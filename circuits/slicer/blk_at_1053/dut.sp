* Adapted from Analog Circuits SKY130. analogtobi_1053, core. See docs/blocks.md.
.subckt blk_at_1053 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n8 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n12 vout1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vout2 vdd vdd ${pmos} ${mir}
${prefix}7 n10 vclk1 vss vss ${nmos} ${width}
${prefix}8 n11 vin1 n10 n10 ${nmos} ${width}
${prefix}9 n9 vin2 n10 n10 ${nmos} ${width}
${prefix}10 vout2 vout1 n11 n11 ${nmos} ${width}
${prefix}11 vout1 vout2 n9 n9 ${nmos} ${width}
${prefix}12 n12 vclk2 vss vss ${nmos} ${width}
${prefix}13 n8 vclk2 vss vss ${nmos} ${width}
.ends blk_at_1053
