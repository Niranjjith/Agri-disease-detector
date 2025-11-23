import tensorflow as tf
import tensorflow.keras as keras

def build_vit(input_shape=(224, 224, 3), num_classes=3):
    vit = keras.applications.ViT(
        include_top=False,
        input_shape=input_shape,
        pooling="avg"
    )

    x = keras.layers.Dense(256, activation="relu")(vit.output)
    output = keras.layers.Dense(num_classes, activation="softmax")(x)

    model = keras.Model(inputs=vit.input, outputs=output)

    model.compile(
        optimizer="adam",
        loss="categorical_crossentropy",
        metrics=["accuracy"]
    )

    return model
