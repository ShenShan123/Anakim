* Adapted from Analog Circuits SKY130. analogtobi_2003, core. See docs/blocks.md.
.subckt blk_at_2003 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n7 n10 ${pmos} ${mir}
${prefix}2 n8 vin1 n7 n10 ${pmos} ${mir}
${prefix}3 n7 n5 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n9 n12 vss ${nmos} ${width}
${prefix}5 n8 n9 n11 vss ${nmos} ${width}
${prefix}6 n12 n8 vss vss ${nmos} ${width}
${prefix}7 n11 n8 vss vss ${nmos} ${width}
${prefix}8 n5 n6 vss vss ${nmos} ${width}
${prefix}9 n5 n5 vdd vdd ${pmos} ${mir}
R10 vdd n6 10k
${prefix}11 n13 n6 vss vss ${nmos} ${width}
${prefix}12 n6 n6 vss vss ${nmos} ${width}
${prefix}13 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n13 vdd vdd ${pmos} ${mir}
.ends blk_at_2003
