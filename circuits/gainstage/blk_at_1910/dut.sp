* Adapted from Analog Circuits SKY130. analogtobi_1910, core. See docs/blocks.md.
.subckt blk_at_1910 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}2 n6 vin2 n9 vss ${nmos} ${width}
${prefix}3 n9 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n6 n8 vss vss ${nmos} ${width}
${prefix}8 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
R10 n5 vss 10k
R11 vdd n8 10k
${prefix}12 n8 n8 n5 vss ${nmos} ${width}
.ends blk_at_1910
