* Adapted from Analog Circuits SKY130. analogtobi_1040, core. See docs/blocks.md.
.subckt blk_at_1040 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 n11 vb2 vss vss ${nmos} ${width}
${prefix}6 n12 vin2 n11 vss ${nmos} ${width}
${prefix}7 n13 vin1 n11 vss ${nmos} ${width}
${prefix}8 vout1 vclk1 vin2 vss ${nmos} ${width}
${prefix}9 vout1 vb3 n12 vss ${nmos} ${width}
${prefix}10 vout2 vb3 n13 vss ${nmos} ${width}
${prefix}11 vout2 vclk1 vin1 vss ${nmos} ${width}
${prefix}12 vout2 vclk2 vout1 vss ${nmos} ${width}
.ends blk_at_1040
