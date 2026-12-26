* Adapted from Analog Circuits SKY130. analogtobi_2004, core. See docs/blocks.md.
.subckt blk_at_2004 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n8 n11 ${pmos} ${mir}
${prefix}2 n9 vin1 n8 n11 ${pmos} ${mir}
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n10 n13 vss ${nmos} ${width}
${prefix}5 n9 n10 n12 vss ${nmos} ${width}
${prefix}6 n13 n9 vss vss ${nmos} ${width}
${prefix}7 n12 n9 vss vss ${nmos} ${width}
${prefix}8 n6 n7 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n5 n7 vss vss ${nmos} ${width}
${prefix}12 n7 n5 vdd vdd ${pmos} ${mir}
R13 vdd n7 10k
R14 vdd n5 10k
.ends blk_at_2004
