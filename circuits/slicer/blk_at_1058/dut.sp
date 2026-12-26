* Adapted from Analog Circuits SKY130. analogtobi_1058, core. See docs/blocks.md.
.subckt blk_at_1058 vclk1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n7 vclk1 n9 vdd ${pmos} ${mir}
${prefix}2 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}5 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}8 n8 vclk1 vss vss ${nmos} ${width}
${prefix}9 vout2 vin2 n8 vss ${nmos} ${width}
${prefix}10 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}11 n9 n7 vout2 vss ${nmos} ${width}
${prefix}12 n7 n9 vout1 vss ${nmos} ${width}
.ends blk_at_1058
