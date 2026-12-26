* Adapted from Analog Circuits SKY130. analogtobi_0806, core. See docs/blocks.md.
.subckt blk_at_0806 vclk1 vdd vin1 vout1 vss
${prefix}1 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}2 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}7 vin1 n9 vout1 vss ${nmos} ${width}
${prefix}8 n5 vclk1 vss vss ${nmos} ${width}
${prefix}9 n6 vout1 n5 vss ${nmos} ${width}
${prefix}10 n7 vin1 n5 vss ${nmos} ${width}
${prefix}11 n9 n8 n6 vss ${nmos} ${width}
${prefix}12 n8 n9 n7 vss ${nmos} ${width}
C13 vout1 vss 1p
.ends blk_at_0806
