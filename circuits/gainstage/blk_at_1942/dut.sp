* Adapted from Analog Circuits SKY130. analogtobi_1942, core. See docs/blocks.md.
.subckt blk_at_1942 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n8 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n6 vss vss ${nmos} ${width}
${prefix}4 n8 n11 n12 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n13 vdd ${pmos} ${mir}
${prefix}6 n13 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n6 n6 vss vss ${nmos} ${width}
${prefix}9 n6 n7 vdd vdd ${pmos} ${mir}
R10 vb1 vss 10k
${prefix}11 n7 n9 vb1 vss ${nmos} ${width}
${prefix}12 n9 vb1 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n7 vdd vdd ${pmos} ${mir}
.ends blk_at_1942
