* Adapted from Analog Circuits SKY130. analogtobi_1046, core. See docs/blocks.md.
.subckt blk_at_1046 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}2 n11 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vout2 n9 vdd ${pmos} ${mir}
${prefix}4 vout2 vout1 n9 vdd ${pmos} ${mir}
${prefix}5 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vclk1 vss vss ${nmos} ${width}
${prefix}7 n10 vin1 n8 vss ${nmos} ${width}
${prefix}8 n11 vin2 n8 vss ${nmos} ${width}
${prefix}9 vout1 n10 vss vss ${nmos} ${width}
${prefix}10 vout1 vout2 vss vss ${nmos} ${width}
${prefix}11 vout2 vout1 vss vss ${nmos} ${width}
${prefix}12 vout2 n11 vss vss ${nmos} ${width}
.ends blk_at_1046
