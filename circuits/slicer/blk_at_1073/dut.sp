* Adapted from Analog Circuits SKY130. analogtobi_1073, core. See docs/blocks.md.
.subckt blk_at_1073 vclk1 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
${prefix}1 vout2 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}4 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}5 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n12 vclk1 vss vss ${nmos} ${width}
${prefix}8 n13 vin4 n12 vss ${nmos} ${width}
${prefix}9 n11 vin3 n12 vss ${nmos} ${width}
${prefix}10 n9 vclk1 vss vss ${nmos} ${width}
${prefix}11 n13 vin2 n9 vss ${nmos} ${width}
${prefix}12 n11 vin1 n9 vss ${nmos} ${width}
${prefix}13 vdd vclk1 n13 vss ${nmos} ${width}
${prefix}14 vdd vclk1 n11 vss ${nmos} ${width}
${prefix}15 vout2 n14 vss vss ${nmos} ${width}
${prefix}16 n14 n10 n13 vss ${nmos} ${width}
${prefix}17 n10 n14 n11 vss ${nmos} ${width}
${prefix}18 vout1 n10 vss vss ${nmos} ${width}
.ends blk_at_1073
