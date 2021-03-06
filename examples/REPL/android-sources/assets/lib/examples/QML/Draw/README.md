## Note about calling JS from Lisp

It's certainly neither very clean nor very efficient to call the JS functions
like it's done here (converting floats to strings and call the JS interpreter
from Lisp).

If you want/need a better, faster approach, you would need Qt 5.15 (not
available as installer, so you need to compile it yourself).

The below code is not tested, but should work:

### QML

```
  function line(double: x1, double: y1, double: x2, double: y2) {
    ctx.moveTo(x1, y1)
    ctx.lineTo(x2, y2)
  }
```

### Lisp

```
  (q! |line| *canvas* x1 y1 x2 y2)
```

As you can see, Qt 5.15 supports **type annotations** in JS, which is very
convenient here and simplifies/speeds up things a lot!

With Qt versions prior to Qt 5.15, you could use something similar, but it
would require some boilerplate:
```
  (qlet ((x1 "QVariant(double)" x1)
         (y1 "QVariant(double)" y1)
         (x2 "QVariant(double)" x2)
         (y2 "QVariant(double)" y2))
    (q! |line| *canvas* x1 y1 x2 y2))
```

