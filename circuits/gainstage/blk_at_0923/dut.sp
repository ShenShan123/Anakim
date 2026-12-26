* Adapted from Analog Circuits SKY130. analogtobi_0923, core. See docs/blocks.md.
.subckt blk_at_0923 ib1 vb1 vb2 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vss vcm1 ib1 vdd ${pmos} ${mir}
${prefix}2 vout1 n11 ib1 vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 n11 ib1 vdd ${pmos} ${mir}
${prefix}5 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vb2 vss vss ${nmos} ${width}
${prefix}7 vout2 vin2 n10 vss ${nmos} ${width}
${prefix}8 vout1 vin1 n10 vss ${nmos} ${width}
R9 n11 vout2 10k
R10 vout1 n11 10k
.ends blk_at_0923
