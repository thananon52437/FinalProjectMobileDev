/// <reference path="../pb_data/types.d.ts" />
migrate((app) => {
  const collection = app.findCollectionByNameOrId("pbc_4092854851")

  // update field
  collection.fields.addAt(4, new Field({
    "hidden": false,
    "id": "select4037694829",
    "maxSelect": 1,
    "name": "category",
    "presentable": false,
    "required": true,
    "system": false,
    "type": "select",
    "values": [
      "Electronics",
      "Clothing",
      "Food",
      "Books",
      "Other"
    ]
  }))

  return app.save(collection)
}, (app) => {
  const collection = app.findCollectionByNameOrId("pbc_4092854851")

  // update field
  collection.fields.addAt(4, new Field({
    "hidden": false,
    "id": "select4037694829",
    "maxSelect": 1,
    "name": "category_Other",
    "presentable": false,
    "required": true,
    "system": false,
    "type": "select",
    "values": [
      "Electronics",
      "Clothing",
      "Food",
      "Books",
      "Other"
    ]
  }))

  return app.save(collection)
})
