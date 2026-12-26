* Adapted from Analog Circuits SKY130. analogtobi_2009, core. See docs/blocks.md.
.subckt blk_at_2009 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n8 n12 ${pmos} ${mir}
${prefix}2 n9 vin1 n8 n12 ${pmos} ${mir}
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n9 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n9 vss vss ${nmos} ${width}
${prefix}7 n13 n9 vss vss ${nmos} ${width}
${prefix}8 n6 n7 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n7 vb1 vdd vdd ${pmos} ${mir}
R12 n10 vss 10k
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 vb1 n7 n10 vss ${nmos} ${width}
.ends blk_at_2009
