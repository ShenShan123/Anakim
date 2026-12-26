* Adapted from Analog Circuits SKY130. analogtobi_1078, core. See docs/blocks.md.
.subckt blk_at_1078 vclk1 vclk2 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
${prefix}1 vout2 vout1 n16 vdd ${pmos} ${mir}
${prefix}2 vout1 vout2 n16 vdd ${pmos} ${mir}
${prefix}3 n16 vclk2 vdd vdd ${pmos} ${mir}
${prefix}4 n14 n17 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n17 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 n11 vss vss ${nmos} ${width}
${prefix}9 vout2 n15 vss vss ${nmos} ${width}
${prefix}10 vout2 vout1 vss vss ${nmos} ${width}
${prefix}11 vout1 vout2 vss vss ${nmos} ${width}
${prefix}12 n12 vclk1 vss vss ${nmos} ${width}
${prefix}13 n14 vin4 n12 vss ${nmos} ${width}
${prefix}14 n10 vin3 n12 vss ${nmos} ${width}
${prefix}15 n13 vclk1 vss vss ${nmos} ${width}
${prefix}16 n14 vin2 n13 vss ${nmos} ${width}
${prefix}17 n10 vin1 n13 vss ${nmos} ${width}
${prefix}18 n15 n18 n14 vss ${nmos} ${width}
${prefix}19 n11 n18 n10 vss ${nmos} ${width}
.ends blk_at_1078
