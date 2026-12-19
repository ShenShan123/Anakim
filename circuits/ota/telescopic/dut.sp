* Telescopic OTA with supply-tracking ideal cascode biases.
.subckt telescopic ip im out bias vdd vss
Ebn bn vss vol='0.78*v(vdd)'
Ebp bp vss vol='0.30*v(vdd)'
${prefix}1 left ip src vss ${nmos} ${inp}
${prefix}2 right im src vss ${nmos} ${inp}
${prefix}3 ref bn left vss ${nmos} ${inp}
${prefix}4 out bn right vss ${nmos} ${inp}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 a ref vdd vdd ${pmos} ${mir}
${prefix}7 b ref vdd vdd ${pmos} ${mir}
${prefix}8 ref bp a vdd ${pmos} ${mir}
${prefix}9 out bp b vdd ${pmos} ${mir}
.ends telescopic
