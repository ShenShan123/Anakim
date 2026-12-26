* Adapted from Analog Circuits SKY130. analogtobi_1055, core. See docs/blocks.md.
.subckt blk_at_1055 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n13 vclk2 vss vss ${nmos} ${width}
${prefix}2 vout1 vclk2 vss vss ${nmos} ${width}
${prefix}3 vout1 vout2 vss vss ${nmos} ${width}
${prefix}4 vout2 vout1 vss vss ${nmos} ${width}
${prefix}5 vout2 vclk2 vss vss ${nmos} ${width}
${prefix}6 n9 vin1 n8 vss ${nmos} ${width}
${prefix}7 n10 vin2 n8 vss ${nmos} ${width}
${prefix}8 n8 vclk1 n13 n13 ${nmos} ${width}
${prefix}9 vout1 n9 n12 vdd ${pmos} ${mir}
${prefix}10 vout2 n10 n11 vdd ${pmos} ${mir}
${prefix}11 n12 vout2 vdd vdd ${pmos} ${mir}
${prefix}12 n11 vout1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vclk1 vdd vdd ${pmos} ${mir}
C15 n13 vss 1p
.ends blk_at_1055
