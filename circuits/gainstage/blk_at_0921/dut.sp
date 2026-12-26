* Adapted from Analog Circuits SKY130. analogtobi_0921, core. See docs/blocks.md.
.subckt blk_at_0921 vb1 vb2 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n13 n9 n12 vdd ${pmos} ${mir}
${prefix}2 n11 vcm1 n12 vdd ${pmos} ${mir}
${prefix}3 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n13 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vss vss ${nmos} ${width}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 vout2 vin2 n10 vss ${nmos} ${width}
${prefix}10 vout1 vin1 n10 vss ${nmos} ${width}
R11 n9 vout2 10k
R12 vout1 n9 10k
.ends blk_at_0921
