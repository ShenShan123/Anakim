* Adapted from Analog Circuits SKY130. analogtobi_0316, core. See docs/blocks.md.
.subckt blk_at_0316 ib1 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb2 vss vss ${nmos} ${width}
${prefix}2 vout1 vb2 vss vss ${nmos} ${width}
${prefix}3 n9 vin1 ib1 vss ${nmos} ${width}
${prefix}4 n10 vin2 ib1 vss ${nmos} ${width}
${prefix}5 vout2 n10 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}8 n10 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_0316
