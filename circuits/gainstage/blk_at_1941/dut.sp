* Adapted from Analog Circuits SKY130. analogtobi_1941, core. See docs/blocks.md.
.subckt blk_at_1941 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 n7 vin2 n8 vss ${nmos} ${width}
${prefix}3 n8 n5 vss vss ${nmos} ${width}
${prefix}4 n7 n9 n10 vdd ${pmos} ${mir}
${prefix}5 vout1 n9 n11 vdd ${pmos} ${mir}
${prefix}6 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}8 n5 n5 vss vss ${nmos} ${width}
${prefix}9 n5 n6 vdd vdd ${pmos} ${mir}
R10 vdd n12 10k
R11 n6 vss 10k
${prefix}12 n6 n6 n12 vdd ${pmos} ${mir}
.ends blk_at_1941
